import { state } from "./stateManager.js";

// Mocking the screen awareness for now
let mockTick = 0;

export function getContext() {
  mockTick++;
  const now = Date.now();
  state.consecutiveIdleMs += 2000; // Assuming ~2s tick rate

  // Simulate user suddenly moving mouse
  const simulatedActive = Math.random() > 0.7;
  if (simulatedActive) {
    state.consecutiveIdleMs = 0;
  }

  // Define logical boundaries
  const idleLong = state.consecutiveIdleMs > 10000; // 10s idle
  
  // Simulate randomly switching app
  let newApp = false;
  let switchedAppName = "";
  if (mockTick % 10 === 0) {
    newApp = true;
    switchedAppName = Math.random() > 0.5 ? "YouTube" : "VS Code";
    state.consecutiveIdleMs = 0; // Switching app means active
    state.currentApp = switchedAppName;
  }

  // Simulate user is stuck (mostly idle + didn't switch apps recently)
  const userStuck = state.consecutiveIdleMs > 6000 && !newApp;

  return {
    idleLong,
    userStuck,
    activeUsage: simulatedActive,
    newApp,
    switchedAppName
  };
}