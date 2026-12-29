
extends Node2D

var score: int = 0
var level_start_score: int = 0

# Alt edilen cupcake sayısı
var cupcakes: int = 0
var level_start_cupcakes: int = 0

# Gizli sondaki pasta alındı mı?
var cake_collected: bool = false


# Donut toplandığında skoru artır
func add_score():
	score += 1


# Cupcake alt edildiğinde sayacı artır
func add_cupcake():
	cupcakes += 1


# Yeni oyuna başlarken bütün sayaçları sıfırla
func reset_game():
	score = 0
	level_start_score = 0
	cupcakes = 0
	level_start_cupcakes = 0
	cake_collected = false


# Bölüme başladığımızdaki skoru kaydet
func save_level_score():
	level_start_score = score
	level_start_cupcakes = cupcakes


# Ölünce bölüm başlangıcındaki skora dön
func restore_level_score():
	score = level_start_score
	cupcakes = level_start_cupcakes
	cake_collected = false


# Sonraki bölümü yükle
func load_next_level(next_scene: PackedScene):
	get_tree().change_scene_to_packed(next_scene)
