import { state } from "../behavior/stateManager.js";
import { updateMood } from "../behavior/moodEngine.js";
import { getContext } from "../behavior/triggerEngine.js";
import { getAction } from "../behavior/actionMapper.js";

import { playAnimation } from "./animationManager.js";
import { speak } from "../dialogue/dialogueManager.js";
import { getDialogueForMood } from "../dialogue/dialoguePool.js";

let x = 100;
let direction = 1;
const GENERAL_COOLDOWN = 15000; // 15 seconds generic cooldown
const APP_SWITCH_COOLDOWN = 20000; 
const STUCK_COOLDOWN = 45000;

export function updateChibi() {
  const now = Date.now();
  const context = getContext();

  if (state.mood !== "chatting" && state.mood !== "thinking") {
    state.mood = updateMood(context);
  }

  state.action = getAction(state.mood);

  // Intentional Speech triggers
  if (state.mood !== "chatting" && state.mood !== "thinking" && state.mood !== "sleep") {
    
    // Trigger: Switched Apps
    if (context.newApp && now > state.cooldowns.appSwitch) {
      speak(getDialogueForMood("playful", context.switchedAppName));
      state.cooldowns.appSwitch = now + APP_SWITCH_COOLDOWN;
      state.lastSpoke = now;
    }
    // Trigger: User Stuck
    else if (context.userStuck && now > state.cooldowns.stuckPrompt) {
      speak(getDialogueForMood("helpful"));
      state.cooldowns.stuckPrompt = now + STUCK_COOLDOWN;
      state.lastSpoke = now;
    }
    // Trigger: Chaotic Silly Action
    else if (state.mood === "silly" && now > (state.lastSpoke + 5000)) {
        speak(getDialogueForMood("silly"));
        state.lastSpoke = now;
    }
    // General Idle Chatter (Reduced frequency heavily)
    else if (state.mood === "calm" && now > (state.lastSpoke + GENERAL_COOLDOWN)) {
       if (Math.random() < 0.05) { // Only a 5% chance if the long cooldown expired
          speak(getDialogueForMood("calm"));
          state.lastSpoke = now;
       }
    }
  }

  playAnimation(state.action);

  // Movement Logic
  const chibi = document.getElementById("chibi");
  if (!chibi) return;

  const canMove = state.mood !== "chatting" && 
                  state.mood !== "thinking" && 
                  state.mood !== "sleep";

  if (canMove) {
    // Only walk occasionally if calm, walk more if playful
    const shouldWalk = state.mood === "playful" || (state.action === "walk" && Math.random() > 0.5);
    
    if (shouldWalk) {
        x += direction * 5;
        if (x > window.innerWidth - 200 || x < 0) {
            direction *= -1;
        }
        chibi.style.transform = `translateX(${x}px)`;
    }
  } else if (state.mood === "sleep") {
      // Small z-axis or visual sleep indicator handled by animation, no X movement
  }
}