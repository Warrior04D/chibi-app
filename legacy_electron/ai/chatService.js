import { addMemory, getHistory } from "./memoryStore.js";

// A mock AI for Version 1 MVP
export async function sendMessage(userMessage) {
  addMemory({ role: 'user', content: userMessage });

  // Simulate network delay
  await new Promise(resolve => setTimeout(resolve, 1000 + Math.random() * 1000));

  let responseText = "";
  const lowerMsg = userMessage.toLowerCase();

  // Very basic mock intelligence
  if (lowerMsg.includes("hello") || lowerMsg.includes("hi")) {
    responseText = "Hello there! I'm watching your screen. jk not yet.";
  } else if (lowerMsg.includes("help") || lowerMsg.includes("error")) {
    responseText = "Hmm... looks like an issue. Want me to take a look? (I can't read screens yet!)";
  } else if (lowerMsg.includes("code") || lowerMsg.includes("bug")) {
    responseText = "Coding time! Don't forget to take breaks.";
  } else {
    const genericAnswers = [
      "That's interesting!",
      "Tell me more about it.",
      "I'm just a little chibi, I don't know much yet.",
      "Are you procrastinating? 😏",
      "I agree completely! (What did you say?)",
    ];
    responseText = genericAnswers[Math.floor(Math.random() * genericAnswers.length)];
  }

  addMemory({ role: 'assistant', content: responseText });
  return responseText;
}
