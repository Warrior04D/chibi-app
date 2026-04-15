let bubble = null;
let interval = null;
let hideTimeout = null;
let isVisible = false;

export function speak(text) {
  const chibi = document.getElementById("chibi");
  if (!chibi) return;

  // 🛑 CRITICAL FIX
  if (isVisible) return;

  isVisible = true;

  if (!bubble) {
    bubble = document.createElement("div");
    bubble.className = "speech";
    document.body.appendChild(bubble);
  }

  bubble.innerText = text;
  bubble.style.display = "block";

  if (interval) clearInterval(interval);
  if (hideTimeout) clearTimeout(hideTimeout);

  interval = setInterval(() => {
    const rect = chibi.getBoundingClientRect();

    bubble.style.left = rect.left + rect.width / 2 - 50 + "px";
    bubble.style.top = rect.top - 40 + "px";
  }, 50);

  hideTimeout = setTimeout(() => {
    bubble.style.display = "none";
    clearInterval(interval);
    interval = null;
    isVisible = false; // ✅ allow next speech
  }, 3000);
}