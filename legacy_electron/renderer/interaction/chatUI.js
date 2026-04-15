import { sendMessage } from "../../ai/chatService.js";
import { state } from "../behavior/stateManager.js";
import { speak } from "../dialogue/dialogueManager.js";

export function initChat(chibiElement) {
  const chatContainer = document.getElementById("chat-container");
  const chatForm = document.getElementById("chat-form");
  const chatInput = document.getElementById("chat-input");
  const chatMessages = document.getElementById("chat-messages");

  // Toggle chat on chibi click
  chibiElement.addEventListener("click", () => {
    chatContainer.classList.toggle("hidden");
    if (!chatContainer.classList.contains("hidden")) {
      chatInput.focus();
      // change mood to chatting
      state.mood = "chatting"; 
    } else {
      state.mood = "calm";
    }
  });

  chatForm.addEventListener("submit", async (e) => {
    e.preventDefault();
    const text = chatInput.value.trim();
    if (!text) return;

    // Add user message to UI
    addMessage(text, "user");
    chatInput.value = "";
    
    // Stop chibi from moving/spawning random dialogue
    state.mood = "thinking";
    speak("...");

    try {
      const response = await sendMessage(text);
      addMessage(response, "chibi");
      speak(response); // also show speech bubble
      state.mood = "chatting"; // go back to chatting
    } catch (err) {
      console.error(err);
      addMessage("...I'm having trouble thinking.", "chibi");
      speak("Oops, my brain disconnected!");
      state.mood = "silly";
    }
  });

  function addMessage(text, sender) {
    const div = document.createElement("div");
    div.classList.add("chat-msg", sender);
    div.textContent = text;
    chatMessages.appendChild(div);
    chatMessages.scrollTop = chatMessages.scrollHeight; // auto-scroll
  }
}
