export function getAction(mood) {
  switch (mood) {
    case "calm": return "idle";
    case "playful": return Math.random() > 0.5 ? "walk" : "look";
    case "helpful": return "react";
    case "silly": return "spin";
    case "sleep": return "sleep";
    default: return "idle";
  }
}