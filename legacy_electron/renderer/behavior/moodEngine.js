import { state } from "./stateManager.js";

export function updateMood(context) {
  const now = Date.now();

  // If currently silly, check if the duration expired
  if (state.mood === "silly") {
      if (now > state.sillyTimeout) {
          state.mood = "calm"; // duration ended
      } else {
          return "silly"; // stay silly
      }
  }

  // Sleep overrides everything if truly idle for a long time
  if (context.idleLong && state.consecutiveIdleMs > 15000) {
      if (!state.isSleeping) {
          // just fell asleep
      }
      state.isSleeping = true;
      return "sleep";
  } else {
      state.isSleeping = false;
  }

  // Active triggers
  if (context.userStuck) return "helpful";
  if (context.newApp || context.activeUsage) return "playful";

  // Rare chaotic state (once in a while when calm)
  if (state.mood === "calm" && Math.random() < 0.05) { // 5% chance on tick
      state.sillyTimeout = now + (Math.random() * 10000 + 5000); // 5 to 15 seconds
      return "silly";
  }

  return "calm";
}