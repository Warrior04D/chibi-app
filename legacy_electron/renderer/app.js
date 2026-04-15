import { updateChibi } from "./chibi/chibiController.js";
import { initChat } from "./interaction/chatUI.js";

const chibiElement = document.getElementById("chibi");
initChat(chibiElement);
setInterval(() => {
  updateChibi();
}, 2000); // run every 2 second
