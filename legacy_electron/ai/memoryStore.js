// Stores recent messages
const history = [];
const MAX_HISTORY = 10;

export function addMemory(message) {
  history.push(message);
  if (history.length > MAX_HISTORY) {
    history.shift(); // keep it small
  }
}

export function getHistory() {
  return [...history];
}

export function clearMemory() {
  history.length = 0;
}
