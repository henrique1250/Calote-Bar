extends Area3D

@onready var minigame_ui: CanvasLayer = $Ui_Minigame_Cachaca
@onready var objeto_para_mostrar: MeshInstance3D = $Copo

var pode_interagir: bool = false
var npc_dono: NpcGeneric = null

func _ready() -> void:
	if objeto_para_mostrar:
		objeto_para_mostrar.visible = false
	
	npc_dono = _encontrar_npc_dono()

func _encontrar_npc_dono() -> NpcGeneric:
	var atual: Node = self
	while atual:
		if atual is NpcGeneric:
			return atual
		atual = atual.get_parent()
	push_warning("AreaCopo não encontrou um NpcGeneric como ancestral!")
	return null

func interagir() -> void:
	if pode_interagir:
		abrir_minigame()

func mostrar_objeto() -> void:
	if objeto_para_mostrar:
		objeto_para_mostrar.visible = true
		pode_interagir = true
		print("Objeto mostrado")
	else:
		print("Nenhum objeto configurado")
	
func esconder_objeto() -> void:
	if minigame_ui:
			minigame_ui.visible = false
			objeto_para_mostrar.visible = false
			print("Objeto escondido")

func abrir_minigame() -> void:
	if minigame_ui:
		pode_interagir = false
		minigame_ui.visible = true
		if minigame_ui.has_method("ativar_minigame"):
			minigame_ui.ativar_minigame()
		print("Minigame do copo iniciado!")
