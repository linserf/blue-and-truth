extends Node
var is_hit :bool = false
const ATTACK_AREA_GROUP := "crino_attack"
const CRINO_GROUP := "crino"
var attack_hit_id :int = 0
enum action{ idle,attackG1,attackG2,attackG3,attackS_Start,attackS_middle,attackS_end,attackW,shoot,jump,flshstep }
enum attack_area_e{idle,attackG1,attackG2,attackG3,attackW,attackS}
enum shoot_type{shoot,shoot_air,shootW,shootS}
var enable_attack_area : attack_area_e =attack_area_e.idle
