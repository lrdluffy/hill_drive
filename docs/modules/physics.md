# Physics
**Purpose:** move the car over the terrain and decide when a run ends.

**How it works:** two wheels with springs and dampers, drive force limited by grip, and torque around the center of mass. The time step is fixed at 1/120 s, so speed does not depend on frame rate. Weight and wheel size set the resistance in the swamp. Coins and fuel cans (first at 50 m, then every 100 m) are collected on contact.

**Usage:** create a `World` with a car, terrain and upgrade levels, then call `advance(dt, gas:, brake:)` each frame. `GamePage` reads its position and state.

**End of run:** the driver's head touches the ground, fuel runs out, or 250 m is reached (not in endless mode).

**Limitations:** only the head point of the body collides with the ground.
