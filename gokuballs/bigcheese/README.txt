THE BIG CHEESE BOSS FIGHT  (folder: bigcheese)

Drop this folder next to your other fight folders so it sits at res://bigcheese/
Open res://bigcheese/bigcheese.tscn and press F6 to test the whole fight.

FILES
  bigcheese.tscn    the office: cubicles, platform, mirror, moon window, Corey, UI layers
  bigcheese.gd      the fight (same systems as the Trippie fight in ruckus.gd)
  cheesedude.gd     character wrapper. Copes with missing models and missing animations
  stockmarket.gd    the portfolio panel and the money mechanic

IT USES THESE FILES FROM YOUR PROJECT (it does not change them)
  cory.gd, cory.tscn, medalwhip.gd, fwoosh.gd (warning circles, lanes and shockwaves),
  pewpew.gd + shaders, fighthud.gd (boss bar, hearts, title card), scribblebox.gd,
  postfx.gdshader, chickenscratch.ttf, honker.gd, menu.gd

CONTROLS (on top of the usual Trippie fight controls)
  1 / 2 / 3   flip a stock between LONG and CASH
  4           cash out everything
  7 / Space / Enter   skip dialogue, retry when you're cooked

STOCK RULES
  Net worth sets your damage. While you are in debt every hit HEALS him.
  Hits on him pay a small commission. Getting hit costs money. Margin Call crashes the market.
  Tune everything on the "stocks" node: leverage, volatility, start money, damage range.

DRAG THESE INTO bigcheese.tscn (root node, Inspector). Placeholders show until you do.
  Burj Model      the Big Cheese (and his reflection in the mirror)
  Wolf Model      the Sigma wolf
  Kitten Model    the quant kittens (6 are used)
  Chocolate Model optional Dubai chocolate bar
  Animation names  fill in the three dictionaries (logical name -> your animation name):
    Big Cheese: idle walk slam throw tired sad chocolate howl grab lying crush yell
    Wolf:       idle walk slam throw tired howl lying crush pounce
    Kitten:     idle walk yell pet dash throw dead
  If you have a moves library, name it res://cheesemoves.res / res://wolfmoves.res / res://kittenmoves.res
  and it is loaded automatically (same as the rapper fighters do).
  Optional: res://evilskin.gdshader gives the white hit flash.

SOUNDS (set the names in "Sound names"; defaults reuse sounds you already have)
  Voice for the Big Cheese: change "voices" (default yapex). New suggestions: a Big Cheese yap,
  kitten yells, howl, moon-eating crunch, finger crush, stock up and stock down blips.
  Music: fight_music (default fightloop) and wolf_music (default ragebeat).

OTHER THINGS TO EDIT IN THE SCENE
  cubicles/Cubicle0..5   move or restyle them (each needs a Seat marker)
  mirror, moon, platform  replace the placeholder meshes with your art
  Dialogue lines, hp numbers, kitten count, shockwave sizes are all exported on the root.

AFTER THE FIGHT
  Set Next Scene on the root. It goes through res://loading.tscn like the other scenes.
