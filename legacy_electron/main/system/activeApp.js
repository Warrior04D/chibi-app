const activeWin = require("active-win");

async function getActiveApp() {
  return await activeWin();
}