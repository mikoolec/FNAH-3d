extends MarginContainer

@onready var url_input: LineEdit = $App/PasekAdresu/UrlInput
@onready var content_zone: Control = $App/ContentZone
@onready var progress_bar: ProgressBar = $App/PasekAdresu/UrlInput/PageProgressBar

var current_tween: Tween
var is_loading_page = false

@export var Google: PackedScene
@export var Skibidi: PackedScene
@export var Sharepoint: PackedScene
@export var Email: PackedScene
@export var Allegro: PackedScene
@export var WagrowiecZhp: PackedScene
@export var noInternet: PackedScene
@export var err404: PackedScene

# Rejestr stron: "wpisywany link": "ścieżka do sceny"
var INTERNET_PAGES: Dictionary = {}

var current_page_node: Node = null
var current_page_url: String = ""

func _ready() -> void:
	INTERNET_PAGES = {
		"google.pl": Google,
		"skibidi.pl": Skibidi,
		"sharepoint.com": Sharepoint,
		"email.com": Email,
		"allegro.pl": Allegro,
		"wagrowiec.zhp.wlkp.pl": WagrowiecZhp,
		"noIntenet": noInternet,
		"404": err404
	}
	
	progress_bar.value = 0.0
	progress_bar.hide()
	# Podłączamy wciśnięcie Enter w pasku adresu
	url_input.text_submitted.connect(_on_url_submitted)
	# Ładujemy stronę startową na początek
	#load_page("google.pl")

func _on_url_submitted(new_url: String) -> void:
	# Czyszczenie wpisu z wielkich liter i spacji
	var clean_url = new_url.strip_edges().to_lower()
	load_page(clean_url)

func load_page(url: String) -> void:
	if is_loading_page: 
		return
		
	# 1. Usunięcie starej strony z ekranu, jeśli jakaś jest
	if current_page_node:
		current_page_node.queue_free()
	current_page_url = url
	
	# 2. Sprawdzenie, czy strona istnieje w naszym "internecie"
	var page_scene: PackedScene = null
	if INTERNET_PAGES.has(url):
		page_scene = INTERNET_PAGES[url]
	else:
		page_scene = INTERNET_PAGES["404"] # Jeśli nie ma, daj błąd 404
	
	if not NetworkManager.is_connected_to_internet: 
		page_scene = INTERNET_PAGES["noIntenet"]
		if page_scene:
			current_page_node = page_scene.instantiate()
			content_zone.add_child(current_page_node)
		return
		
	is_loading_page = true
	var success = await loadProgress(1.5)
	
	if !success: 
		page_scene = INTERNET_PAGES["noIntenet"]
	
	if page_scene:
		current_page_node = page_scene.instantiate()
		content_zone.add_child(current_page_node)
		url_input.text = url # Aktualizujemy pasek adresu
	
	is_loading_page = false

func _on_search_pressed() -> void:
	_on_url_submitted(url_input.text)

var _load_id: int = 0   # nowe ładowanie wypiera stare

func loadProgress(load_time: float):
	_load_id += 1
	var my_id := _load_id
	progress_bar.value = 0.0
	progress_bar.show()

	var progress := 0.0   # 0..1
	while progress < 1.0:
		if my_id != _load_id:
			return NetworkManager.is_connected_to_internet   # wyparte przez nowsze ładowanie

		# W dowolnym momencie może wypaść internet
		if not NetworkManager.is_connected_to_internet:
			NetworkManager.end_transfer(&"browser_page")
			progress_bar.hide()
			return false

		NetworkManager.report_transfer(&"browser_page")
		progress += get_process_delta_time() / (load_time * NetworkManager.effective_multiplier())
		progress_bar.value = 100.0 * sin(clampf(progress, 0.0, 1.0) * PI / 2.0)
		await get_tree().process_frame

	NetworkManager.end_transfer(&"browser_page")
	progress_bar.hide()

	if not NetworkManager.is_connected_to_internet:
		return false

	return true
