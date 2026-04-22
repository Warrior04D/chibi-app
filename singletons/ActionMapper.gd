extends Node
# Maps a mood to a concrete action (animation) based on notes/Behavior.txt:
#   Calm     -> idle, sit, sleep
#   Playful  -> walk, look, small reactions
#   Helpful  -> react (minimal movement)
#   Silly    -> spin / stumble / weird walk
#
# "look" / "react" / "spin" don't yet have animation frames, so we gracefully
# fall back to the closest available animation. This keeps the system ready
# for when those assets land.

const MOOD_ACTIONS := {
	"calm":    ["idle", "idle", "idle", "sit", "sleep"], # weighted: idle dominates
	"playful": ["walk", "walk", "idle", "idle"],         # roams but pauses
	"helpful": ["idle", "sit"],                          # attentive, minimal motion
	"silly":   ["walk", "idle"],                         # placeholder until silly anim exists
	"sleep":   ["sleep"],
	"chatting":["idle"],
	"thinking":["idle"],
}

# When the chibi's mood changes we pick a fresh action. Within a mood we
# occasionally re-roll so behaviour doesn't feel frozen.
func pick_action(mood: String) -> String:
	var options: Array = MOOD_ACTIONS.get(mood, ["idle"])
	return options[randi() % options.size()]

# Whether an action implies horizontal movement across the screen.
func is_moving_action(action: String) -> bool:
	return action == "walk"
