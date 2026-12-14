THE BIG CHEESE BOSS FIGHT  (folder: bigcheese)

Put this folder at res://bigcheese/, open bigcheese.tscn and press F6.
res://burj.glb must exist (it does in your project).
The visuals use Forward+ features (SSAO, volumetric fog, glow, ACES tonemap). On the Compatibility
renderer the scene still works but looks flatter.

FILES
  bigcheese.tscn    the office, mirror, moon window, skyline, ticker, Corey, UI layers
  bigcheese.gd      the fight (same systems as the Trippie fight)
  cheesedude.gd     character wrapper (fits models to a height, aura glow, rim light, anim names)
  stockmarket.gd    the portfolio panel and money mechanic
  shaders/          officefloor, officewall, monitor (live stock charts), moon, skyline (city with a
                    tower, stars), ticker (scrolling stock tape), platform (gold hologram rings),
                    rim (edge glow on the boss, wolf and kittens, also does the hit flash),
                    mirror (real planar reflection)
  wolf.scn          your lycan, slimmed, with its animations built in:
                    idle walk run pounce howl crush throw claw tired lying
  wolfhand.scn      just the wolf's hands (extracted from its skin weights) for the crush attack
  kitten.glb + kittenmoves.res   your cat; walk (0-2.5s) run (2.5-3.83s) jump idle

WHAT CHANGED THIS TIME
  - The wolf now has a proper stance (arms down, hunched, knees bent) and ten animations. They sit
    inside wolf.scn so nothing external is needed.
  - The finger-crush attack: the wolf's real left and right hand (scaled up x16) slam down from the
    sky with the fingers pointing at the floor. A warning circle appears under every fingertip.
    Settings on the root: Hand Scale, Hand Tip Radius, Hand Model.
  - The mirror is a real reflection (a second camera rendered from behind the glass). It shows the
    boss, Corey and the room, and only renders while it is on screen.
  - Lighting and shaders: see the shaders folder, plus the Environment on "worldenvironment".

DRAG-INS ON THE ROOT NODE: Burj Model, Wolf Model, Kitten Model, Hand Model, Chocolate Model.
Animation name maps, heights, dialogue, sound names and the stock rules are all exported there too.
