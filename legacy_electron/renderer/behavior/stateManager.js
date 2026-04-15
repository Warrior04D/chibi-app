export const state = {
  mood: "calm",           // calm, playful, helpful, silly, chatting, thinking
  action: "idle",         // idle, walk, look, react, spin, sleep
  isSleeping: false,
  sillyTimeout: 0,        // to track short duration of silly mood
  lastSpoke: 0,           // strict global cooldown
  lastInteraction: Date.now(),
  consecutiveIdleMs: 0,
  currentApp: "Desktop",
  
  // Specific Cooldowns to prevent getting annoyed
  cooldowns: {
    appSwitch: 0,
    stuckPrompt: 0
  }
};