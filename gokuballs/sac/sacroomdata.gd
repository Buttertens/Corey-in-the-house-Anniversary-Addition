extends Node2D

## calm = no fighting, fight = locked until every enemy is dead, boss = Mom
@export_enum("calm", "fight", "boss") var kind := "fight"
