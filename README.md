# Sequence Detector "1011" (Moore, overlapping)

## Spec
- Input: 1 bit per clock. Output `det` = 1 for one cycle after `1011` is seen.
- Overlapping: in `1011011011`, `det` pulses 3 times.
- Synchronous active-high reset → state A.

## Design
- Moore FSM, 5 states (A–E). State = matched prefix:
  A = nothing, B = "1", C = "10", D = "101", E = "1011".
- `det` depends only on the current state (`assign det = (state == E)`).
- `nxt = state` default at the top of `always_comb` prevents latch inference.
- `default: nxt = A` recovers from illegal encodings 5–7.

## Verification
- Directed stimulus `1011011011`, driven on the negative clock edge to avoid races with the DUT sampling on the positive edge.
- Reset held for 2 cycles; 3 extra cycles after the last bit so the final detection is observed.
- Expected: `det` high at t = 65, 95, 125 (`$display` on posedge samples values just before the edge).
- Assertions (planned):
  - `state inside {A,B,C,D,E}`
  - `det |-> (state == E)`
  - `((state == D) && in) |=> (state == E)`
  - `!(state inside {A,B,C,D,E}) |=> (state == A)`

## Results
- 3 detections confirmed on Icarus Verilog (4-state) and Verilator (2-state).
- Icarus shows X on `det` before the first reset edge; Verilator starts at 0 (= state A), so the X is hidden.

## Bugs found
- **Enum cast error on Icarus:** `nxt = in ? B : A;` failed with "requires an explicit cast" (the `?:` result was treated as int). Rewrote as `if (in) nxt = B; else nxt = A;`.
- **`for` loop operators:** wrote `i = 0` in the condition (assigns 0, so the loop never runs) and `int i == 9` in the init (a comparison, so it doesn't compile). Fixed to `for (int i =
