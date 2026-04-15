export const dialoguePool = {
  calm: [
    "What are we working on today?",
  ],
  playful: [
    "Ooo, what’s this?",
    "This looks fun 👀"
  ],
  helpful: [
    "Still here… want a hint?",
    "I think I can help 👀",
    "Hmm… this again? Want me to take a look?"
  ],
  silly: [
    "I totally get this… I don’t 😅"
  ],
  sleep: [
    "Zzz...",
    "..."
  ]
};

export function getDialogueForMood(mood, specificTrigger = null) {
  if (specificTrigger === "youtube") {
      return "This looks fun 👀";
  }
  
  const pool = dialoguePool[mood] || dialoguePool.calm;
  return pool[Math.floor(Math.random() * pool.length)];
}