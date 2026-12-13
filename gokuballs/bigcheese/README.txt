THE BIG CHEESE BOSS FIGHT  (folder: bigcheese)

Put this folder at res://bigcheese/ then open bigcheese.tscn and press F6 to test the whole fight.
Your burj.glb must be at res://burj.glb (it already is in your project).

FILES
  bigcheese.tscn    the office: cubicles, platform, mirror, moon window, Corey, UI layers
  bigcheese.gd      the fight (same systems as the Trippie fight in ruckus.gd)
  cheesedude.gd     character wrapper: fits any model to a height, plays animations by logical
                    name, aura effect, tolerates missing animations
  stockmarket.gd    the portfolio panel and the money mechanic
  kitten.glb        your bipedal cat (copy). kittenmoves.res = its animation split into
                    walk (0-2.5s), run (2.5-3.83s), jump (3.83-4.7s), idle (4.8-6.08s)
  wolf.scn          your lycan, slimmed (see below). wolfmoves.res = new wolf animations

THE WOLF (it was 115 MB / 368,000 triangles)
  - fur cards thinned by about 80% and set to cut-out transparency (no alpha sorting)
  - 4 invisible eye-occlusion meshes removed
  - textures cut to 512 (head 1024), compressed, roughness/metal/AO maps dropped
  - result: 7 MB / about 55,000 triangles
  - its single 15 second, 1800-track motion clip was replaced by small animations:
    idle, walk, pounce, howl, crush, throw, tired (a few bone tracks each)
  - tweak fur thickness or texture size by rerunning my build or tell me and I will redo it

ANIMATION MAPS (root node > Animation names). Logical name -> animation in the model
  Big Cheese: idle, walk=strut ("tough walk"), slam=kick, throw=wave, yell=wave,
              chocolate=perform, howl=perform, aura=perform, tired/sad=sitting, lying
  Aura moves (perform / wave) also switch on a gold aura glow with particles and a pulsing light.
  Wolf: idle walk crush throw tired howl pounce (aura = howl, glows blue)
  Kitten: idle walk run(dash) jump(yell/throw)

SIZES (root node): Burj Height 8, Wolf Height 6.5, Kitten Height 2.2. Any model is auto-fitted.

USES FROM YOUR PROJECT (nothing is changed)
  cory.gd, cory.tscn, medalwhip.gd, fwoosh.gd, pewpew.gd + shaders, fighthud.gd,
  scribblebox.gd, postfx.gdshader, chickenscratch.ttf, honker.gd, menu.gd

CONTROLS (on top of the Trippie fight controls)
  1 / 2 / 3   flip a stock between LONG and CASH,   4 cash out
  7 / Space / Enter   skip dialogue, retry when you're cooked

STOCK RULES
  Net worth sets your damage. In debt every hit heals him. Hits pay commission, getting hit costs
  money, Margin Call crashes the market. Tune it on the "stocks" node.

SOUNDS: names are on the root node (Sound names). Defaults reuse existing sounds.
  New ones worth adding: Big Cheese voice, kitten yells, howl, moon crunch, stock blips.
AFTER THE FIGHT: set Next Scene on the root (it goes through res://loading.tscn).
