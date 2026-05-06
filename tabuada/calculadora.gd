extends Control

# 📦 Estados
var numero_atual: String = ""
var numero_anterior: float = 0.0
var operacao_atual: String = ""
var aguardando_segundo_numero: bool = false

# 🎨 Cores
var cores = {
	"+": Color("#4CAF50"),
	"−": Color("#FFC107"),
	"×": Color("#F44336"),
	"÷": Color("#2196F3")
}

# 📍 Referências
@onready var expressao_label = $VBoxContainer/PanelContainer/VBoxContainer/expressao_label
@onready var resultado_label = $VBoxContainer/PanelContainer/VBoxContainer/resultado_label
@onready var painel = $VBoxContainer/PanelContainer


func _ready() -> void:
	# conecta todos os botões do grupo
	for botao in get_tree().get_nodes_in_group("botoes"):
		botao.pressed.connect(_on_button_pressed.bind(botao.text))


# 🔘 Função principal
func _on_button_pressed(valor: String) -> void:
	if valor.is_valid_float():
		digito_pressionado(valor)

	elif valor in ["+", "−", "×", "÷"]:
		operacao_pressionada(valor)

	elif valor == "=":
		calcular_resultado()

	elif valor == "C":
		resetar_calculadora()


# 🔢 Número
func digito_pressionado(valor: String) -> void:
	if aguardando_segundo_numero:
		numero_atual = ""
		aguardando_segundo_numero = false

	numero_atual += valor
	resultado_label.text = numero_atual


# ➕ Operação
func operacao_pressionada(op: String) -> void:
	if numero_atual == "":
		return

	numero_anterior = numero_atual.to_float()
	operacao_atual = op
	aguardando_segundo_numero = true

	expressao_label.text = numero_atual + " " + op

	mudar_cor(cores[op])


# 🧮 Resultado
func calcular_resultado() -> void:
	if numero_atual == "" or operacao_atual == "":
		return

	var segundo_numero = numero_atual.to_float()
	var resultado = 0.0

	# 🚫 divisão por zero
	if operacao_atual == "÷" and segundo_numero == 0.0:
		resultado_label.text = "Erro! 🚫"
		return

	match operacao_atual:
		"+":
			resultado = numero_anterior + segundo_numero
		"−":
			resultado = numero_anterior - segundo_numero
		"×":
			resultado = numero_anterior * segundo_numero
		"÷":
			resultado = numero_anterior / segundo_numero

	expressao_label.text = str(numero_anterior) + " " + operacao_atual + " " + str(segundo_numero)
	resultado_label.text = "= " + str(resultado)

	numero_atual = str(resultado)
	operacao_atual = ""
	aguardando_segundo_numero = true


# 🎨 Cor dinâmica
func mudar_cor(cor: Color) -> void:
	var estilo = painel.get_theme_stylebox("panel").duplicate()
	estilo.bg_color = cor
	painel.add_theme_stylebox_override("panel", estilo)


# 🔁 Reset
func resetar_calculadora() -> void:
	numero_atual = ""
	numero_anterior = 0.0
	operacao_atual = ""
	aguardando_segundo_numero = false

	expressao_label.text = ""
	resultado_label.text = "0"

	mudar_cor(Color("#424242")) # cinza neutro
