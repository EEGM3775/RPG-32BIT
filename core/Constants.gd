extends Node

# ===== CONSTANTES GLOBAIS DO JOGO =====

# === GRUPOS DE NODES ===
const GROUP_PLAYERS = "players"
const GROUP_NPCS = "npcs"
const GROUP_ITEMS = "items"
const GROUP_ENEMIES = "enemies"
const GROUP_ENTITIES = "entities"
const GROUP_INTERACTIVE = "interactive_objects"
const GROUP_REGIONS = "regions"
const GROUP_UI = "ui"

# === CAMINHOS DE NODES ===
const PATH_MAIN = "/root/Main"
# PATH_SPRITE_MANAGER removido - sistema descentralizado
const PATH_REGION_MANAGER = "/root/Main/RegionManager"
const PATH_UI_OVERLAY = "/root/Main/UIOverlay"
const PATH_GAME_MANAGER = "/root/GameManager"

# === CONFIGURAÇÕES DE GAMEPLAY ===
const TILE_SIZE = 16
const REGION_WIDTH = 1600
const REGION_HEIGHT = 1200

# Player Constants
const PLAYER_SPEED = 150.0
const PLAYER_MAX_HEALTH = 100
const PLAYER_INTERACTION_RANGE = 64.0
const PLAYER_SIZE = Vector2(24, 32)

# NPC Constants
const NPC_DEFAULT_SPEED = 50.0
const NPC_INTERACTION_RANGE = 48.0
const NPC_DIALOGUE_COOLDOWN = 2.0
const NPC_SIZE = Vector2(32, 48)

# Combat Constants
const DAMAGE_NUMBER_DURATION = 1.0
const KNOCKBACK_FORCE = 100.0
const CRITICAL_HIT_MULTIPLIER = 2.0

# UI Constants
const UI_FADE_DURATION = 0.3
const UI_NOTIFICATION_DURATION = 3.0
const UI_TRANSITION_SPEED = 0.5

# === LAYERS DE RENDERIZAÇÃO ===
const LAYER_BACKGROUND = 0
const LAYER_GROUND = 1
const LAYER_OBJECTS = 2
const LAYER_ENTITIES = 3
const LAYER_EFFECTS = 4
const LAYER_UI = 5

# === TIPOS DE ITENS ===
enum ItemType {
	WEAPON,
	ARMOR,
	CONSUMABLE,
	MATERIAL,
	QUEST,
	MISC
}

# === RARIDADES ===
enum ItemRarity {
	COMMON,
	UNCOMMON,
	RARE,
	EPIC,
	LEGENDARY
}

# === ESTADOS DE ENTIDADE ===
enum EntityState {
	IDLE,
	MOVING,
	ATTACKING,
	DEFENDING,
	DEAD,
	INTERACTING
}

enum MovementState {
	IDLE,
	MOVING,
	DASHING,
	STUNNED,
	FROZEN
}

enum CombatState {
	PASSIVE,
	ALERT,
	COMBAT,
	RETREATING
}

enum NPCType {
	FRIENDLY,
	NEUTRAL,
	HOSTILE,
	TRADER
}

enum AIState {
	IDLE,
	PATROL,
	CHASE,
	COMBAT,
	RETREAT,
	DIALOGUE
}

enum GameState {
	MENU,
	PLAYING,
	PAUSED,
	INVENTORY,
	DIALOGUE,
	COMBAT,
	LOADING,
	GAME_OVER
}

# === DIREÇÕES ===
enum Direction {
	UP,
	DOWN,
	LEFT,
	RIGHT
}

# === TIPOS DE REGIÃO ===
enum RegionType {
	CITY,
	FOREST,
	DESERT,
	MOUNTAINS,
	SWAMP,
	CAVE
}

func _ready():
	print("Constants loaded - Sistema de constantes globais ativo")
