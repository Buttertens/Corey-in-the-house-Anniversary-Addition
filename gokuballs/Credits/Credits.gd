extends Control
## Godot 4.x scrolling credits. Attach this to Credits.tscn's root Control.
## All resources are referenced from res://Credits/.

const CREDITS_FONT: Font = preload("res://Credits/SFC Tighttree Sub.ttf")

@export var scroll_speed: float = 48.0
@export var pause_at_end: float = 2.5
@export var title_text: String = "CREDITS"
@export var subtitle_text: String = "A frankly unreasonable number of people were involved"

var _scroll: ScrollContainer
var _credits_column: VBoxContainer
var _ending_timer := 0.0
var _finished := false

const CREDITS := [
    {"name": "ELI MAYBERRY", "roles": "Modeling • Sound Design • Music • Animation • Programming", "bits": [
        "Chief Executive of Making the Thing Do The Thing", "Senior Vice President of Polygon Encouragement",
        "Personally calibrated 400 imaginary knobs", "Director of suspiciously specific button noises",
        "Head of putting the little guy over there", "Lead consultant for decorative mathematics",
        "Maintainer of the unofficial vibe spreadsheet", "Assistant to the regional atmosphere manager",
        "Inventor of the emotionally significant rectangle", "Oversaw all known and several unknown beeps",
        "Certified distributor of premium digital dust", "Responsible for keeping the pixels in a union"
    ]},
    {"name": "CHARLIE FRENCH", "roles": "Modeling", "bits": [
        "Deputy Minister of Unnecessary Edges", "Senior cube rotation specialist",
        "Head of making objects look vaguely object-shaped", "Lead investigator of suspicious vertices",
        "Assistant regional triangle supervisor", "Personally approved several thousand angles",
        "Director of tiny invisible screws", "Keeper of the ceremonial polygon",
        "Consultant for the Department of Smoothness", "Chief architect of absolutely nothing in particular",
        "Responsible for 3D-ing the 3D bits", "Honorary chair of the committee for more bevels"
    ]},
    {"name": "FINLAY DAVIES", "roles": "Modeling", "bits": [
        "Assistant to the Assistant Texture Wizard", "Head of the Department of Round-ish Things",
        "Senior manager of imaginary scaffolding", "Lead supervisor of decorative lumps",
        "Chief inspector of suspiciously flat surfaces", "Personally counted at least seven polygons",
        "Director of the Unnecessarily Detailed Pebble", "Consultant for advanced shape-shaped shapes",
        "Keeper of the backup backup backup mesh", "Deputy coordinator of model-related affairs",
        "Invented a new way to look at a cube", "Responsible for several very convincing bumps"
    ]},
    {"name": "ISAAC FREDERICK", "roles": "Modeling • 2D Art • Animation", "bits": [
        "Chief doodle logistics officer", "Director of the Department of Moving Pictures",
        "Senior advisor on lines that go places", "Head of making the little people little",
        "Lead researcher into advanced squiggle theory", "Personally negotiated with several keyframes",
        "Keeper of the sacred sketchbook", "Assistant commissioner of visual nonsense",
        "Oversaw the great ellipse migration", "Chief distributor of tasteful pixels",
        "Consultant for the International Bureau of Wobble", "Responsible for making still things less still"
    ]},
    {"name": "JACOB LILLEDAHL", "roles": "Modeling • Mogging", "bits": [
        "Grand Chancellor of Unscheduled Mogging", "Senior consultant for standing slightly taller",
        "Director of the Department of Jawline Affairs", "Chief officer of polygonal confidence",
        "Personally raised the average aura by 3.7%", "Keeper of the ceremonial mirror",
        "Lead researcher in advanced mogodynamics", "Deputy Minister of Looking Busy",
        "Head of the Unreasonably Powerful Silhouette Unit", "Consultant for premium-grade posture",
        "Responsible for several devastating side profiles", "Honorary professor of applied mogistry"
    ]},
    {"name": "CHASE MOAREFI", "roles": "Modeling • Team Mascot • Emotional Support / Pocket Friend", "bits": [
        "Official morale-based life support system", "Chief pocket-sized operations coordinator",
        "Head of the Department of Being There", "Senior snack-adjacent consultant",
        "Keeper of the emergency good vibes", "Director of tiny ceremonial pep talks",
        "Lead specialist in standing around supportively", "Personally reassured the loading bar",
        "Deputy mascot of the wider mascot community", "Chief inspector of team spirit",
        "Responsible for one (1) emotional support", "Honorary guardian of the communal brain cell"
    ]},
    {"name": "ROWAN GREENWOOD", "roles": "Modeling • Animation • Programming", "bits": [
        "Supreme administrator of the miscellaneous folder", "Chief architect of the digital spaghetti bridge",
        "Director of the Department of Things That Work", "Senior advisor on making it happen somehow",
        "Personally renamed several files FINAL_final2", "Keeper of the forbidden semicolon",
        "Lead engineer of the invisible machinery", "Assistant regional manager of the future",
        "Head of the committee for pressing buttons", "Chief wrangler of unruly pixels",
        "Consultant for highly technical nonsense", "Responsible for at least one functioning thing"
    ]}
]

const GUESTS := [
    ["FEEBLE BOBBER", "Chief Consultant for Damp Cardboard"],
    ["GREEN PLUCKER", "Senior Vice President of Leaf Administration"],
    ["MILDRED SPOON", "Director of Spoon-Adjacent Research"],
    ["BINGUS McFLAT", "Lead Specialist in Flatulence Logistics"],
    ["CRUMBLY STEVE", "Keeper of the Emergency Crumb"],
    ["GARY THUNDERPANTS", "Regional Weather Trouser Coordinator"],
    ["PENNY WOBBLE", "Assistant to the Assistant of Wobble"],
    ["LORD BEANSWORTH", "Baron of Legume-Based Affairs"],
    ["SOGGY PHIL", "Chief Hydration of the Carpet"],
    ["TREVOR GLORP", "Senior Glorp Technician"],
    ["DOT MATRIXON", "Deputy Minister of Decorative Dots"],
    ["BARNABY TOAST", "Toast Texture Quality Assurance"],
    ["KIP FANDANGLE", "Director of Unscheduled Shenanigans"],
    ["WILMA CRANK", "Chief Crankshaft of the Vibe Engine"],
    ["NORBERT PLOP", "Head of Strategic Plopping"],
    ["JUNE BUGGINS", "Consultant for Insect-Adjacent Meetings"],
    ["REGINALD FIZZ", "Fizzics Department Chair"],
    ["TINY HUGE", "Large-Scale Tiny Object Coordinator"],
    ["MOOSE BISCUIT", "Senior Biscuit Wildlife Liaison"],
    ["PERCIVAL SOCK", "Director of Lost Laundry Relations"],
    ["BEANS O'MALLEY", "Chief Bean Counting Officer"],
    ["QUINCY DRIP", "Lead Water Drop Choreographer"],
    ["BORT WIGGLES", "Assistant Wiggle Engineer"],
    ["SIR PUDDINGTON", "Royal Pudding Texture Consultant"]
]

const GUEST_TASKS := [
    "Approved the ceremonial loading screen", "Counted the vibes (results inconclusive)",
    "Provided one moderately useful suggestion", "Tested the theoretical underside of a menu",
    "Maintained the office collection of imaginary rocks", "Ensured all invisible buttons were present",
    "Supervised the strategic placement of nonsense", "Performed a routine inspection of the air",
    "Advised against excessive soup", "Organized the annual meeting of the pixels",
    "Confirmed that the game is, in fact, game-shaped", "Provided logistical support to a nearby thought"
]

func _ready() -> void:
    # A default theme font is inherited by every Label in this scene.
    var credits_theme := Theme.new()
    credits_theme.default_font = CREDITS_FONT
    theme = credits_theme
    _build_ui()

func _process(delta: float) -> void:
    if not is_instance_valid(_scroll) or not is_instance_valid(_credits_column):
        return

    # Use the content's measured height rather than the hidden scrollbar's
    # max_value/page values, which can be unreliable with hidden scrollbars.
    var content_height := _credits_column.get_combined_minimum_size().y
    var viewport_height := _scroll.size.y
    var max_scroll := maxf(1.0, content_height - viewport_height)

    _scroll.scroll_vertical += int(round(scroll_speed * delta))
    if _scroll.scroll_vertical >= max_scroll:
        # Loop straight back to the beginning. No end pause.
        _scroll.scroll_vertical = 0

func _unhandled_key_input(event: InputEvent) -> void:
    if event.is_pressed() and not event.is_echo():
        if event.keycode == KEY_ESCAPE or event.keycode == KEY_ENTER or event.keycode == KEY_SPACE:
            _finish()

func _build_ui() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_STOP

    var bg := ColorRect.new()
    bg.color = Color("#090b12")
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(bg)

    var glow := ColorRect.new()
    glow.color = Color("#111a2b")
    glow.anchor_right = 1.0
    glow.anchor_bottom = 0.34
    glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(glow)

    var header := VBoxContainer.new()
    header.anchor_left = 0.08
    header.anchor_right = 0.92
    header.anchor_top = 0.035
    header.anchor_bottom = 0.19
    header.add_theme_constant_override("separation", 5)
    header.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(header)

    var title := Label.new()
    title.text = title_text
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 42)
    title.add_theme_color_override("font_color", Color("#f4f1de"))
    header.add_child(title)

    var subtitle := Label.new()
    subtitle.text = subtitle_text
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 13)
    subtitle.add_theme_color_override("font_color", Color("#9ba8bd"))
    header.add_child(subtitle)

    _scroll = ScrollContainer.new()
    _scroll.name = "CreditsScroll"
    _scroll.anchor_left = 0.13
    _scroll.anchor_right = 0.87
    _scroll.anchor_top = 0.22
    _scroll.anchor_bottom = 0.91
    _scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    # Keep the vertical scrollbar functional; hide it visually with a transparent style.
    _scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
    _scroll.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(_scroll)

    _credits_column = VBoxContainer.new()
    _credits_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _credits_column.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
    _credits_column.add_theme_constant_override("separation", 13)
    _scroll.add_child(_credits_column)

    _add_spacer(70)
    _add_section("THE PEOPLE WHO ACTUALLY DID THE THING")
    for person in CREDITS:
        _add_person(person["name"], person["roles"], person["bits"])

    _add_spacer(30)
    _add_section("ADDITIONAL DEPARTMENTS OF QUESTIONABLE NECESSITY")
    for index in range(GUESTS.size()):
        var guest: Array = GUESTS[index]
        var tasks: Array[String] = []
        for i in range(4):
            tasks.append(GUEST_TASKS[(i + index) % GUEST_TASKS.size()])
        _add_person(guest[0], guest[1], tasks)

    _add_spacer(30)
    _add_section("THANK YOU FOR PRETENDING TO READ ALL OF THAT")
    _add_line("No printers were harmed in the making of these credits.", 15, Color("#9ba8bd"))
    _add_line("Some polygons may have been emotionally inconvenienced.", 13, Color("#74839b"))
    _add_spacer(260)

    # Wait one frame so the ScrollContainer has measured its full content height.
    await get_tree().process_frame
    _scroll.scroll_vertical = 0

func _add_section(value: String) -> void:
    var label := Label.new()
    label.text = value
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    label.add_theme_font_size_override("font_size", 17)
    label.add_theme_color_override("font_color", Color("#e8bd72"))
    _credits_column.add_child(label)
    _add_spacer(10)

func _add_person(person_name: String, roles: String, contributions: Array) -> void:
    var name_label := Label.new()
    name_label.text = person_name
    name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    name_label.add_theme_font_size_override("font_size", 24)
    name_label.add_theme_color_override("font_color", Color("#f4f1de"))
    _credits_column.add_child(name_label)

    var roles_label := Label.new()
    roles_label.text = roles
    roles_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    roles_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    roles_label.add_theme_font_size_override("font_size", 12)
    roles_label.add_theme_color_override("font_color", Color("#e8bd72"))
    _credits_column.add_child(roles_label)

    for contribution in contributions:
        _add_line("— " + str(contribution), 14, Color("#c1cada"))
    _add_spacer(24)

func _add_line(value: String, font_size: int, color: Color) -> void:
    var label := Label.new()
    label.text = value
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", color)
    _credits_column.add_child(label)

func _add_spacer(height: float) -> void:
    var spacer := Control.new()
    spacer.custom_minimum_size.y = height
    _credits_column.add_child(spacer)

func _finish() -> void:
    queue_free()
