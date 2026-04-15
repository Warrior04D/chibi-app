let frame = 0;
const totalFrames = 4;

export function playAnimation(action) {
  const chibi = document.getElementById("chibi");
  if (!chibi) return;

  chibi.style.backgroundImage = `url("./chibi/assets/idle/Idel5.jpg")`;
}