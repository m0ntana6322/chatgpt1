HeroEditor.FIRST_TIME_EDITOR = 300 -- Первое время на редактор
HeroEditor.FIRST_DNK_COUNTER = 600 -- Количество днк на первое создание
HeroEditor.TIME_EDITOR = 181 -- Время на редактор
HeroEditor.TIME_TO_DISABLE_EDITOR = 90 -- Время через которое деактивируется редактор
HeroEditor.BONUS_DNK_COST_TO_EDITOR = 100 -- На какое количество днк будет увеличиваться бонус за уход в редактор
HeroEditor.BONUS_DNK_LOW_LEVEL = 400 -- Самым маленьким лвлам
HeroEditor.TIME_TO_START_GAME_FIRST = 90 -- Начальная задержка до начала игры
HeroEditor.DNK_ASSISTANCE = 75 -- Сколько дается днк за ассист
HeroEditor.attachments_list = -- Название Attachments которые доступны в редакторе (СПЕРЕДИ)
{
    "attach_legs_center",
    "attach_legs_left",
    "attach_legs_right",

    "attach_head",
    "attach_wings",

    "attach_attack1",
    "attach_attack2",

    "attach_bottom_left",
    "attach_bottom_center",
    "attach_bottom_right",

    "attach_top_left",
    "attach_top_center",
    "attach_top_right",

    "attach_other_1",
    "attach_other_2",
    "attach_other_3",
    "attach_other_4",
    "attach_other_5",
    "attach_other_6",
    "attach_other_7",
    "attach_other_8",
}

HeroEditor.attachments_list_back = -- Название Attachments которые доступны в редакторе (ПОЗАДИ)
{
    "attach_head_back",
    "attach_legs_center_back",
    "attach_legs_left_back",
    "attach_legs_right_back",
    "attach_wings",

    "attach_other_1_back",
    "attach_other_2_back",
    "attach_other_3_back",
    "attach_other_4_back",
    "attach_other_5_back",
    "attach_other_6_back",
    "attach_other_7_back",
    "attach_other_8_back",
}

-- Категории прочее
HeroEditor.DEFAULT_OTHER_PRICE = 150 -- Базовая цена
HeroEditor.DEFAULT_OTHER_DUPLICATE_PRICE = 300 -- Увеличение цены за каждый предмет прочее
HeroEditor.DEFAULT_OTHER_MULTIPLIER_PRICE = 200 -- Увеличение цены за каждую копию прочее
HeroEditor.DEFAULT_OTHER_MAX_PRICE = 2000 -- Максимальная цена за прочее

-- Кости для скелета
HeroEditor.SKELETON_DNK_COUNTER_BASE = 100 -- Сколько днк дается за поднятие кости
HeroEditor.SKELETON_DNK_COUNTER_PER_MINUTE = 4 -- На сколько делим время игры чтоб получить множитель
HeroEditor.SKELETON_DNK_COUNTER_MINUTES_MULT = 3 -- Сколько увеличивается бонус днк за множитель
HeroEditor.SKELETON_DNK_COUNTER_BASE_TEAMMATE_RADIUS = 800 -- бонус союзникам в радиусе
HeroEditor.SKELETON_DNK_COUNTER_BASE_TEAMMATE = 75 -- Бонус союзникам

HeroEditor.SKELETON_SPAWN_DELAY = 180 -- Базовое время появления костей
HeroEditor.SKELETON_SPAWN_DELAY_SAVE = {} -- Таблица уникального времени для разницы в команде
HeroEditor.SKELETON_SPAWN_DELAY_SAVE["dire"] = HeroEditor.SKELETON_SPAWN_DELAY + RandomInt(-60, 60)
HeroEditor.SKELETON_SPAWN_DELAY_SAVE["radiant"] = HeroEditor.SKELETON_SPAWN_DELAY + RandomInt(-60, 60)

-- Крылья
HeroEditor.BASE_PRICE_WINGS = 2000

-- Стадии игры
HeroEditor.CURRENT_STATE = 1 -- Текущая стадия редактирования
HeroEditor.CURRENT_TIME = 0 -- Подсчет времени
HeroEditor.STAGES_UNIQUE_TIME = -- Уникальное время стадий редактирования
{
    300,
    300,
    300,
    300,
    300,
}

HeroEditor.NETWORTH_DIFFERENCE_BONUS_ACTIVATED = 10 -- Когда включается бонус на снижение урона (в минутах)
HeroEditor.NETWORTH_DIFFERENCE_COUNTER = 3000 -- Разница в нетворсе какая должна быть для 10%
HeroEditor.NETWORTH_DIFFERENCE_MAX_MULTIPLIER = 3 -- Разница в нетворсе какая должна быть для 10%


-- 
HeroEditor.HOW_KILLS_START_TO_SKELETON = 2 -- Стартовое количество киллов или ассистов для заполнения полоски
HeroEditor.HOW_KILLS_INCREASED_TO_SKELETON = 1 -- На сколько увеличивать киллы после заполнения полоски

-- Настройки с читами
if GameRules:IsCheatMode() then
    HeroEditor.FIRST_DNK_COUNTER = 60000
    HeroEditor.STAGES_UNIQUE_TIME = {5,5,5,5,5}
    --HeroEditor.TIME_TO_DISABLE_EDITOR = 1
end