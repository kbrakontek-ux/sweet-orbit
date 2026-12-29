# Oyunun her yerinden ses çalmak için kullanılan autoload

extends Node

@onready var jump_sfx = $JumpSfx
@onready var coin_pickup_sfx = $CoinPickup
@onready var death_sfx = $DeathSfx
@onready var respawn_sfx = $RespawnSfx
@onready var level_complete_sfx = $LevelCompleteSfx


func _enter_tree():
	# Arka plan müziği bitince baştan başlasın
	$Music.stream.loop = true
