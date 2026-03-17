extends Node

var Orc = "res://Characters/Enemy Spawners/orc_spawner.tscn"
var ArmoredOrc = "res://Characters/Enemy Spawners/armored_orc_spawner.tscn"
var EliteOrc = "res://Characters/Enemy Spawners/elite_orc_spawner.tscn"
var OrcRider = "res://Characters/Enemy Spawners/orc_rider_spawner.tscn"
var Skeleton = "res://Characters/Enemy Spawners/skeleton_spawner.tscn"
var SkeletonArcher = "res://Characters/Enemy Spawners/skeleton_archer_spawner.tscn"
var SkeletonArmored = "res://Characters/Enemy Spawners/skeleton_armored_spawner.tscn"
var SkeletonGreatSwordman = "res://Characters/Enemy Spawners/skeleton_great_swordman_spawner.tscn"

var enemy_spawners = { #key je jemeno levelu
	#SKELETONS
	"0": [],
	"1": [Skeleton],
	"2": [Skeleton],
	"3": [Skeleton,Skeleton,Skeleton],
	"4": [SkeletonArmored],
	"5": [Skeleton,Skeleton,SkeletonArmored],
	"6": [Skeleton,SkeletonArcher],
	"7": [SkeletonGreatSwordman],
	"8": [Skeleton,SkeletonGreatSwordman],
	"9": [SkeletonArmored,SkeletonArmored,SkeletonArcher],
	"10": [Skeleton,SkeletonArcher,SkeletonArmored,SkeletonGreatSwordman], 
	#ORCS
	"11": [Orc],
	"12": [Orc],
	"13": [ArmoredOrc],
	"14": [Orc,ArmoredOrc],
	"15": [Orc,Orc,Orc],
	"16": [EliteOrc],
	"17": [ArmoredOrc],
	"18": [EliteOrc,Orc],
	"19": [EliteOrc,ArmoredOrc,Orc],
	"20": [OrcRider,EliteOrc,ArmoredOrc,Orc],
}

var enemy_base_hp = {
	0: 0,
	1: 100,
	2: 100,
	3: 100,
	4: 150,
	5: 150,
	6: 150,
	7: 300,
	8: 300,
	9: 300,
	10: 500,
	11: 150,
	12: 300,
	13: 300,
	14: 450,
	15: 450,
	16: 450,
	17: 600,
	18: 600,
	19: 600,
	20: 900,
	
}
