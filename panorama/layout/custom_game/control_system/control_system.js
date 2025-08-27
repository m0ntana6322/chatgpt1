GameUI.SetRenderBottomInsetOverride(0);
GameUI.SetRenderTopInsetOverride(0);
GameUI.SetCameraTerrainAdjustmentEnabled(false)
GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_TOP_TIMEOFDAY, false );
GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_TOP_HEROES, false );
GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_FLYOUT_SCOREBOARD, false );
GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_PREGAME_STRATEGYUI, false );
GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_ENDGAME, false );
GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_HERO_SELECTION_TEAMS, false );
GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_ACTION_MINIMAP, false );
GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_SHOP, false );
GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_ITEMS, false );
GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_QUICKBUY, false );
GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_COURIER, false );
GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_ACTION_PANEL, false );

var CURRENT_DNK_COUNTER = 0
var ITEMS_INFO_TABLE = CustomNetTables.GetTableValue("spore_items", "items_info");
let camera, scheduleID;
const SMOOTH_FUNCTION = { CONSTANT: 'CONSTANT', LINEAR: 'LINEAR', EXP1_5: 'EXPO: ^1.5', EXP2: 'EXPO: ^2', EXP4: 'EXPO: ^4' };

function InitCameraRPG()
{
    camera = new Camera();
    if (scheduleID) $.CancelScheduled(scheduleID);
    scheduleID = $.Schedule(0, UpdateCameraRPG);
}

function UpdateCameraRPG()
{
    scheduleID = undefined;
    camera.update();
    scheduleID = $.Schedule(0, UpdateCameraRPG);
}
 
const cameraDefaults = {
    editable: true,
    hideReadonly: true,
    // position
    movementEnabled: true,
    distance: 400,
    offset: [0, 0],
    height: 200,
    movementLerpTime: 1,
    // rotation
    rotationEnabled: true,
    pitch: 390,
    yaw: 0,
    rotationMaximumSpeed: 1000,
    rotationAcceleration: 1000,
    rotationDistanceSmoothing: SMOOTH_FUNCTION.EXP1_5,
}

var IS_NO_DEFAULT_CAMERA = false
var IS_CAMERA_TYPE = "food"

// VECTOR FUNCTIONS
function addVectors(...vectors) {
    const r = [0, 0, 0];
    for (let i = 0; i < 3; i++) {
        r[i] = vectors.reduce((v, vec) => v + (i in vec ? vec[i] : 0), 0);
    }
    return r;
}
function multVector(vector, s) {
    const r = [0, 0, 0];
    for (let i = 0; i < 3; i++) {
        if (i in vector) {
            r[i] = vector[i] * s;
        }
    }
    return r;
}
function lengthVector(vector) {
    return Math.sqrt([0, 1, 2].reduce((sum, i) => sum + (i in vector ? vector[i] : 0), 0));
}
function normalizeAngle(a, minAngle = -180, maxAngle = 180) {
    while (a < minAngle) {
        a += 360;
    }
    while (a > maxAngle) {
        a -= 360;
    }
    return a;
}
function getAngleDistance(a1, a2) {
    const diff = Math.abs(a1 - a2);
    let r = 0;
    if (a1 <= a2) {
        if (diff > 180) {
            r = -(360 - diff);
        } else {
            r = diff;
        }
    } else {
        if (diff > 180) {
            r = 360 - diff;
        } else {
            r = -diff;
        }
    }
    if (Math.abs(r) > 180) {
        $.Msg(`Error\t${a1.toFixed().padStart(3)}\t${a2.toFixed().padStart(3)}\t${r.toFixed().padStart(3)}`)
    }
    return r;
}

function lerp(a, b, t) {
    return a + (b - a) * t;
}

// CAMERA CLASS
class Camera {
    constructor() {
        this.reset();
    }

    reset() {
        this._rotationRawSpeed = 0;
        this._rotationDistanceMultiplier = 1;

        this.CrossHairOpen = false
        this.editable = cameraDefaults.editable;
        this.hideReadonly = cameraDefaults.hideReadonly;
        this.offset = cameraDefaults.offset.slice();
        this.movementLerpTime = cameraDefaults.movementLerpTime;
        this.movementEnabled = cameraDefaults.movementEnabled;
        this.rotationMaximumSpeed = cameraDefaults.rotationMaximumSpeed;
        this.rotationAcceleration = cameraDefaults.rotationAcceleration;
        this.rotationDistanceSmoothing = cameraDefaults.rotationDistanceSmoothing;
        this.rotationEnabled = cameraDefaults.rotationEnabled;
        this.change_default = true
        this.setPitch(cameraDefaults.pitch);
        this.setYaw(cameraDefaults.yaw);
        if (Players.GetTeam(Players.GetLocalPlayer()) == DOTATeam_t.DOTA_TEAM_BADGUYS) {
            this.setYaw(this.getYaw() + 180);
        }
        this.setHeight(cameraDefaults.height);
        this.setDistance(cameraDefaults.distance);
    }

    update() 
    {
        this.updateYaw();
        this.updatePosition();
        this.updateDistance();
    }

    updateDistance() {
        let unit = Players.GetPlayerHeroEntityIndex(Players.GetLocalPlayer());
        let targetDistance = cameraDefaults.distance;
        let LerpMovTime = this.movementLerpTime
        if (HasModifier(unit, "modifier_player_model_creator")) 
        {
            //targetDistance = 800;
        }
        if (IS_NO_DEFAULT_CAMERA) { return }
        
        // Smooth transition between current and target distance
        const deltaTime = Game.GetGameFrameTime();
        const fps = 1 / (deltaTime > 0 ? deltaTime : 1);
        const sqrtFps = Math.sqrt(fps);
        let lerpTime = Math.sqrt(LerpMovTime / 100) / sqrtFps;
        const currentDistance = this.getDistance();
        const newDistance = lerp(currentDistance, targetDistance, lerpTime); 
        if (HasModifier(unit, "modifier_player_model_creator")) 
        {
            this.setDistance(newDistance);
        }
    }

    updatePosition() {
        if (this.movementEnabled && this.getSelectedUnits().length > 0) {
            const deltaTime = Game.GetGameFrameTime();
            const fps = 1 / (deltaTime > 0 ? deltaTime : 1);
            const sqrtFps = Math.sqrt(fps);
            const lerpTime = Math.sqrt(this.movementLerpTime / 100) / sqrtFps;

            const targetPosition = this.getTargetPosition();

            this.setPosition(targetPosition, lerpTime);
            this.updateHeight();
        }
    }

    updateYaw() 
    {
        const cameraPos = GameUI.GetCameraPosition();
        const lookAtPos = GameUI.GetCameraLookAtPosition();
        const directions = Game.Normalized( [lookAtPos[0] - cameraPos[0], lookAtPos[1] - cameraPos[1], lookAtPos[2] - cameraPos[2]] )
        GameEvents.SendCustomGameEventToServer( "GTA_TEST_CAMERA_DIRECTION", {"x":directions[0], "y":directions[1], "z":directions[2]});
        const deltaTime = Game.GetGameFrameTime();

        const distance = this.getYawDistance();
        const direction = Math.sign(distance);

        this._rotationRawSpeed += deltaTime * direction * this.rotationAcceleration;
        this._rotationRawSpeed = Math.sign(this._rotationRawSpeed) * Math.min(this.rotationMaximumSpeed, Math.abs(this._rotationRawSpeed));
        if (Math.abs(distance) < 1) {
            this._rotationRawSpeed = 0;
        }

        if (this.rotationDistanceSmoothing == SMOOTH_FUNCTION.CONSTANT) {
            this._rotationDistanceMultiplier = 1;
        }
        else if (this.rotationDistanceSmoothing == SMOOTH_FUNCTION.LINEAR) {
            this._rotationDistanceMultiplier = Math.abs(distance) / 180;
        }
        else if (this.rotationDistanceSmoothing == SMOOTH_FUNCTION.EXP1_5) {
            this._rotationDistanceMultiplier = Math.abs(distance) / 180;
        }
        else if (this.rotationDistanceSmoothing == SMOOTH_FUNCTION.EXP2) {
            const a = Math.abs(distance) / 180;
            this._rotationDistanceMultiplier = a ** 2;
        }
        else if (this.rotationDistanceSmoothing == SMOOTH_FUNCTION.EXP4) {
            const a = Math.abs(distance) / 180;
            this._rotationDistanceMultiplier = a ** 4;
        }
        else {
            $.Msg(`[ERROR] Unknown rotationDistanceSmoothing: ${this.rotationDistanceSmoothing}`);
            this._rotationDistanceMultiplier = 1;
        }
        let unit = Players.GetPlayerHeroEntityIndex(Players.GetLocalPlayer());
            
        if (HasModifier(unit, "modifier_player_model_creator")) 
        {
            let change = deltaTime * this._rotationDistanceMultiplier * this._rotationRawSpeed;
            this.setYaw(190);
            if (Math.sign(this.getYawDistance()) != direction && Math.abs(this.getYawDistance()) < 45) 
            {
                this._rotationRawSpeed = 0;
                this.setYaw(190);
            }
            this.setPitch(10);
            this.prevCursorPos = null
            this.setHeight(150);
            this.setDistance(450);
            this.change_default = true
        }
        else if (true)
        {
            if (this.change_default)
            {
                this.setHeight(0);
                this.setDistance(1134);
                GameUI.SetCameraPitchMax(60);
                GameUI.SetCameraPitchMin(38);
                GameUI.SetCameraYaw(0);
                this.change_default = false
            }
        }
        else
        {
            this.prevCursorPos = null
        }
    }

    getPitch() { return this._pitch; }
    setPitch(value) 
    { this._pitch = normalizeAngle(value, 335, 440); GameUI.SetCameraPitchMin(this._pitch); GameUI.SetCameraPitchMax(this._pitch); }
    getYaw() { return normalizeAngle(GameUI.GetCameraYaw(), -180, 180); }
    setYaw(value) { GameUI.SetCameraYaw(value); }
    getHeight() { return this.height }
    setHeight(value) { this.height = value; }
    updateHeight() 
    {
        let vLookAtPos = GameUI.GetCameraLookAtPosition();
		let flCurOffset = GameUI.GetCameraLookAtPositionHeightOffset();
        let flCameraRawHeight = vLookAtPos[2] - flCurOffset;
        let unit = Players.GetPlayerHeroEntityIndex(Players.GetLocalPlayer());
        if (HasModifier(unit, "modifier_player_model_creator")) 
        {
            GameUI.SetCameraLookAtPositionHeightOffset(this.height + this.getTargetPosition()[2] - flCameraRawHeight);
        }
        else
        {
            GameUI.SetCameraLookAtPositionHeightOffset(0);
        }
    }  
    getDistance() { return this._distance; }
    setDistance(value) { this._distance = value; GameUI.SetCameraDistance(value); }
    getPosition() { return GameUI.GetCameraPosition(); }
    setPosition(position, lerp = -1) 
    {
        let unit = Players.GetPlayerHeroEntityIndex(Players.GetLocalPlayer());
        if (HasModifier(unit, "modifier_player_model_creator")) 
        {
            GameUI.SetCameraTargetPosition(position, lerp);
        }
    }
    getLookAtPosition() { return GameUI.GetCameraLookAtPosition(); }
    getTargetPosition() 
    {
        const units = this.getSelectedUnits();
        if (units.length == 0) return this.getLookAtPosition();
        const positions = units.map(unit => Entities.GetAbsOrigin(unit));
        let position = addVectors(...positions);
        position = multVector(position, 1 / units.length);
        const angle = this.getYaw() * (Math.PI / 180);
        const cos = Math.cos(angle);
        const sin = Math.sin(angle);
        position = addVectors(position, [
            this.offset[0] * cos - this.offset[1] * sin,
            this.offset[0] * sin + this.offset[1] * cos,
            0
        ]);
        return position;
    }
    getTargetYaw() 
    {
        const units = this.getSelectedUnits();
        if (units.length == 0) return this.getYaw();
        let yaw = 0;
        for (const unit of units) {
            const unitYaw = normalizeAngle(Entities.GetAbsAngles(unit)[1] - 90);
            yaw += unitYaw;
        }
        yaw /= units.length;

        return yaw;
    }
    getYawDistance() 
    {
        return getAngleDistance(normalizeAngle(this.getYaw(), 0, 360), normalizeAngle(this.getTargetYaw(), 0, 360));
    }
    getSelectedUnits() 
    {
        let unit = Players.GetPlayerHeroEntityIndex(Players.GetLocalPlayer());
        const units = Players.GetSelectedEntities(Players.GetLocalPlayer());
        if (units) 
        {
            return units.filter((unit) => Entities.IsAlive(unit));
        }
        return [];
    }
}

function UpdatePlayerCameraDirection()
{
    const cameraPos = GameUI.GetCameraPosition();
    const lookAtPos = GameUI.GetCameraLookAtPosition();
    const directions = Game.Normalized( [lookAtPos[0] - cameraPos[0], lookAtPos[1] - cameraPos[1], lookAtPos[2] - cameraPos[2]] )
    GameEvents.SendCustomGameEventToServer( "GTA_TEST_CAMERA_DIRECTION", {"x":directions[0], "y":directions[1], "z":directions[2]});

    var cross = $("#ControlSystem");
    var crossPos = [cross.actualxoffset + cross.actuallayoutwidth/2, cross.actualyoffset + cross.actuallayoutheight/2];
    var spos = GameUI.GetScreenWorldPosition(crossPos);
    if (spos == null)
    {
        let ent = Players.GetPlayerHeroEntityIndex( Players.GetLocalPlayer() );
        if (ent == -1 || ent == undefined || ent == null)
        {
            $.Schedule(1/200, UpdatePlayerCameraDirection);
            return
        }
        var origin = Entities.GetAbsOrigin(ent);
        var forwardVector = Entities.GetForward(ent);
        var targetX = origin[0] + forwardVector[0] * 200;
        var targetY = origin[1] + forwardVector[1] * 200;
        var targetZ = origin[2] + forwardVector[2] * 200;
        GameEvents.SendCustomGameEventToServer( "GTA_MOUSE_POSITION", {"x":targetX, "y":targetY, "z":targetZ});
    }
    else
    {
        GameEvents.SendCustomGameEventToServer( "GTA_MOUSE_POSITION", {"x":spos[0], "y":spos[1], "z":spos[2]});
    }
    $.Schedule(1/200, UpdatePlayerCameraDirection);
}

////////////////////////////////////////////////////////////
// KEYBOARD SYSTEM ////////////////////////////////////////
//////////////////////////////////////////////////////////
var any_keyboard_movement_active = {}
const english_language_button = 
{
    "q" : "й",
    "w" : "ц",
    "e" : "у",
    "r" : "к",
    "t" : "е",
    "y" : "н",
    "u" : "г",
    "i" : "ш",
    "o" : "щ",
    "p" : "з",
    "a" : "ф",
    "s" : "ы",
    "d" : "в",
    "f" : "а",
    "g" : "п",
    "h" : "р",
    "j" : "о",
    "k" : "л",
    "l" : "д",
    "z" : "я",
    "x" : "ч",
    "c" : "с",
    "v" : "м",
    "b" : "и",
    "n" : "т",
    "m" : "ь",
}
const russian_language_button = 
{
    "й" : "q",
    "ц" : "w",
    "у" : "e",
    "к" : "r",
    "е" : "t",
    "н" : "y",
    "г" : "u",
    "ш" : "i",
    "щ" : "o",
    "з" : "p",
    "ф" : "a",
    "ы" : "s",
    "в" : "d",
    "а" : "f",
    "п" : "g",
    "р" : "h",
    "о" : "j",
    "л" : "k",
    "д" : "l",
    "я" : "z",
    "ч" : "x",
    "с" : "c",
    "м" : "v",
    "и" : "b",
    "т" : "n",
    "ь" : "m",
}

function InitKeyBind()
{
    const letters = "qwertyuiopasdfghjklzxcvbnm".split(''); // Превращаем строку в массив букв
    letters.forEach(letter => {
        const upperCaseLetter = letter.toUpperCase(); // Получаем заглавную версию буквы
        InitKeyBindButton(letter, upperCaseLetter); // Вызываем функцию для каждой буквы
    });
    InitKeyBindButton("leftarrow", "leftarrow")
    InitKeyBindButton("rightarrow", "rightarrow")
    InitKeyBindButton("uparrow", "uparrow")
    InitKeyBindButton("downarrow", "downarrow")
    InitKeyBindButton("Shift", "Shift")
    InitKeyBindButton("Space", "Space")
    InitKeyBindButton("MWHEELDOWN", "MWHEELDOWN", true)
    InitKeyBindButton("MWHEELUP", "MWHEELUP", true)
    InitKeyBindButton("Enter", "Enter")

    InitKeyBindButton("1", "1")
    InitKeyBindButton("2", "2")
    InitKeyBindButton("3", "3")
    InitKeyBindButton("4", "4")
}

function InitKeyBindButton(button_name, code_button, is_javacript)
{
    if (russian_language_button[button_name])
    {
        button_name = russian_language_button[button_name]
    }
    SetKeyBindEvent(button_name, code_button, is_javacript)
    if (english_language_button[button_name])
    {
        SetKeyBindEvent(english_language_button[button_name], code_button, is_javacript)  
    }
}

function SetKeyBindEvent(button_bind, code_button, is_javacript)
{
    const name_bind = "CustomBindEvent" + Math.floor(Math.random() * 99999999);
    Game.AddCommand("+" + name_bind, () => SendGameEventBindPressed(code_button, is_javacript), "", 0);
    Game.AddCommand("-" + name_bind, () => SendGameEventBindUnPressed(code_button, is_javacript), "", 0);
    Game.CreateCustomKeyBind(button_bind, "+" + name_bind);
}

function SendGameEventBindPressed(code_button, is_javacript)
{
    if (is_javacript)
    {
        if (code_button == "MWHEELUP")
        {
            ChangeWeaponEvent(1)
        }
        if (code_button == "MWHEELDOWN")
        {
            ChangeWeaponEvent(-1)
        }
        return
    }
    if (code_button == "Enter")
    {
        if (GameUI.CustomUIConfig().SelectedHairCut)
        {
            GameUI.CustomUIConfig().SelectedHairCut()
        }
        if (GameUI.CustomUIConfig().SelectedEatFood)
        {
            GameUI.CustomUIConfig().SelectedEatFood()
        }
        if (GameUI.CustomUIConfig().SelectedCloth)
        {
            GameUI.CustomUIConfig().SelectedCloth()
        }
        if (GameUI.CustomUIConfig().UpgradeAbility)
        {
            GameUI.CustomUIConfig().UpgradeAbility()
        }
    }
    if (code_button == "uparrow")
    {
        if (GameUI.CustomUIConfig().ChangeHairCutSelected)
        {
            GameUI.CustomUIConfig().ChangeHairCutSelected("up")
        }
        if (GameUI.CustomUIConfig().ChangeFoodSelected)
        {
            GameUI.CustomUIConfig().ChangeFoodSelected("up")
        }
        if (GameUI.CustomUIConfig().ChangeClothSelected)
        {
            GameUI.CustomUIConfig().ChangeClothSelected("up")
        }
    } 
    if (code_button == "downarrow")
    {
        if (GameUI.CustomUIConfig().ChangeHairCutSelected)
        {
            GameUI.CustomUIConfig().ChangeHairCutSelected("down")
        } 
        if (GameUI.CustomUIConfig().ChangeFoodSelected)
        {
            GameUI.CustomUIConfig().ChangeFoodSelected("down")
        } 
        if (GameUI.CustomUIConfig().ChangeClothSelected)
        {
            GameUI.CustomUIConfig().ChangeClothSelected("down")
        } 
    }
    if (code_button == "leftarrow")
    {
        if (GameUI.CustomUIConfig().ChangeAbilitySelected)
        {
            GameUI.CustomUIConfig().ChangeAbilitySelected("up")
        }
    }
    if (code_button == "rightarrow")
    {
        if (GameUI.CustomUIConfig().ChangeAbilitySelected)
        {
            GameUI.CustomUIConfig().ChangeAbilitySelected("down")
        } 
    }

    any_keyboard_movement_active[code_button] = true
    GameEvents.SendCustomGameEventToServer("GTA_BUTTON_PRESSED", {button : code_button});
}

function SendGameEventBindUnPressed(code_button, is_javacript)
{
    if (is_javacript)
    {

        return
    }
    any_keyboard_movement_active[code_button] = false
    GameEvents.SendCustomGameEventToServer("GTA_BUTTON_UNPRESSED", {button : code_button});
}

/////////////////////////////////////////////////////////
// MOUSE SYSTEM ////////////////////////////////////////
///////////////////////////////////////////////////////
var MOUSE_PRESSED_NAME =
{
    0 : "left",
    2 : "center",
    1 : "right",
}
var mouse_is_pressed = false;
var mouse_activated = [false, false];
var mouse_time = [0, 0];
function OnMousePressed(StatusPressed, MouseID)
{
    //if (mouse_is_pressed) { return }
    let mouse_name = MOUSE_PRESSED_NAME[MouseID]
    if (mouse_name == "left" && StatusPressed != "wheeled")
    {
        mouse_is_pressed = true
        mouse_time[MouseID] = 0
        // CheckMouseSchedule(MouseID)
        GameEvents.SendCustomGameEventToServer("GTA_MOUSE_CLICKED_ONETURN", {right_mouse : true, left_mouse : false});
    }
    if (mouse_name == "right" && StatusPressed != "wheeled")
    {
        mouse_is_pressed = true
        mouse_time[MouseID] = 0
        // CheckMouseSchedule(MouseID)
    }
}

GameUI.SetMouseCallback(OnMousePressed);

function CheckMouseSchedule(mouse_id)
{
    let point = GameUI.CustomUIConfig().GetAimPoint()
    if (GameUI.IsMouseDown( mouse_id ))
    {
        mouse_activated[mouse_id] = true
        mouse_time[mouse_id] = mouse_time[mouse_id] + 0.03
        $.Schedule(0, function()
        {
            CheckMouseSchedule(mouse_id) 
        });
        let fast_disable_cross_hair = false
        let modifiers_locked_crosshairs = NO_ATTACK_MODIFIERS
        for (let mod_name of modifiers_locked_crosshairs)
        {
            if (HasModifier(Players.GetPlayerHeroEntityIndex( Players.GetLocalPlayer() ), mod_name))
            {
                fast_disable_cross_hair = true
                break
            }
        }
        if (fast_disable_cross_hair && mouse_id == 1)
        {
            if (GameUI.CustomUIConfig().DisableCrosshair != null)
            {
                GameUI.CustomUIConfig().DisableCrosshair()
            }
        }
        else
        {
            if (mouse_id == 1 && GameUI.CustomUIConfig().EnableCrosshair != null)
            {
                GameUI.CustomUIConfig().EnableCrosshair()
            }   
        }
        GameEvents.SendCustomGameEventToServer("GTA_GET_MOUSE_ACTIVE", {right_mouse : mouse_activated[1], left_mouse : mouse_activated[0], aim_target : GameUI.CustomUIConfig().GetAimTarget(), "x":point[0], "y":point[1], "z":point[2],});
        return
    }
    if (mouse_id == 1 && GameUI.CustomUIConfig().DisableCrosshair != null)
    {
        GameUI.CustomUIConfig().DisableCrosshair()
    }
    mouse_is_pressed = false 
    mouse_activated[mouse_id] = false
    GameEvents.SendCustomGameEventToServer("GTA_GET_MOUSE_ACTIVE", {right_mouse : mouse_activated[1], left_mouse : mouse_activated[0], aim_target : GameUI.CustomUIConfig().GetAimTarget(), "x":point[0], "y":point[1], "z":point[2],});
}

function ChangeWeaponEvent(value)
{
    GameEvents.SendCustomGameEventToServer("GTA_WHILE_CHANGE_WEAPON", {value : value});
}

/////////////////////////////////////////////////
// INIT ////////////////////////////////////////
///////////////////////////////////////////////
//InitKeyBind()
$.Schedule(0, InitCameraRPG);
//UpdatePlayerCameraDirection()

GameEvents.Subscribe("meepo_gta_camera_change_type", StartCameraShop)

function StartCameraShop(data)
{
    IS_NO_DEFAULT_CAMERA = true
    IS_CAMERA_TYPE = data.camera_type
}

GameEvents.Subscribe("meepo_gta_camera_stop", StopCameraShop)

function StopCameraShop(data)
{
    IS_NO_DEFAULT_CAMERA = false
    IS_CAMERA_TYPE = "food"
}

GameEvents.Subscribe("meepo_spore_set_black_screen", meepo_spore_set_black_screen)

function meepo_spore_set_black_screen(data)
{
    let FullBlackScreen = $("#FullBlackScreen")
    if (FullBlackScreen)
    {
        FullBlackScreen.SetHasClass("Visible", data.turn == 1)
    }
}

function CloseEditor()
{
    $("#CloseEditorButton").style.opacity = "0"
    GameEvents.SendCustomGameEventToServer("SPORE_CLOSE_EDITOR", {})
}

if (Game.IsInToolsMode())
{
    meepo_spore_set_black_screen({})
}

var items_list = CustomNetTables.GetTableValue("spore_items", "items_list")

function ChangeColletion(index)
{
    items_list = CustomNetTables.GetTableValue("spore_items", "items_list_"+Players.GetTeam( Players.GetLocalPlayer() ))
    for (child of $("#CollectionsList").Children())
    {
        child.SetHasClass("SelectedCollection", false)
    }
    $("#CollectionsList").GetChild(index).SetHasClass("SelectedCollection", true)
    RegenerateList(items_list[index])
}

function RegenerateList(list)
{
    $("#ItemsList").RemoveAndDeleteChildren()
    for (let value_id in list)
    {
        let item_name = list[value_id]
        CreateItemChoose(item_name)
    }
    DNKUpdater()
}

function CreateItemChoose(item_name)
{
    if (item_name == "")
    {
        let CollectionItem = $.CreatePanel("Panel", $("#ItemsList"), "")
        CollectionItem.AddClass("CollectionItemEmpty")
        CollectionItem.item_name = item_name
        return
    }

    let CollectionItem = $.CreatePanel("Panel", $("#ItemsList"), "")
    CollectionItem.AddClass("CollectionItem")
    CollectionItem.item_name = item_name
    SetHoverStats(CollectionItem, item_name)

    let CollectionItemIndex = $.CreatePanel("Panel", CollectionItem, "")
    CollectionItemIndex.AddClass("CollectionItemIndex")

    let CollectionItemImage = $.CreatePanel("DOTAScenePanel", CollectionItem, "CollectionItemImage", {map:"item_map", light:"light", camera:"camera", particleonly:"false", yawmin:"-45", rotateonhover:"true", yawmax:"45"})
    CollectionItemImage.AddClass("CollectionItemImage")
    CollectionItemImage.hittest = true
    CollectionItemImage.SetUnit(item_name, "", true)
    CollectionItemImage.SetPanelEvent("onactivate", function()
    {
        GameEvents.SendCustomGameEventToServer("SPORE_CHOOSE_ITEM", {item_name : item_name})
    })

    if (ITEMS_INFO_TABLE[item_name] && ITEMS_INFO_TABLE[item_name].price)
    {
        let item_price_panel = $.CreatePanel("Panel", CollectionItem, "")
        item_price_panel.AddClass("item_price_panel")

        let item_price_background = $.CreatePanel("Panel", item_price_panel, "")
        item_price_background.AddClass("item_price_background")

        let item_price_icon = $.CreatePanel("Panel", item_price_background, "")
        item_price_icon.AddClass("item_price_icon")

        let item_price = $.CreatePanel("Label", item_price_background, "")
        item_price.AddClass("item_price")
        item_price.text = ITEMS_INFO_TABLE[item_name].price
    }

    if (Game.IsInToolsMode())
    {
        let CollectionItemLabel = $.CreatePanel("Label", CollectionItem, "")
        CollectionItemLabel.AddClass("CollectionItemLabel")
        CollectionItemLabel.text = item_name
    }

    CollectionItem.SetPanelEvent("onactivate", function()
    {
        GameEvents.SendCustomGameEventToServer("SPORE_CHOOSE_ITEM", {item_name : item_name})
    })
}

GameEvents.Subscribe("meepo_spore_open_hero_editor", meepo_spore_open_hero_editor)

function meepo_spore_open_hero_editor()
{
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_TOP_TIMEOFDAY, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_TOP_HEROES, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_FLYOUT_SCOREBOARD, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_PREGAME_STRATEGYUI, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_ENDGAME, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_HERO_SELECTION_TEAMS, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_ACTION_MINIMAP, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_SHOP, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_ITEMS, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_QUICKBUY, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_COURIER, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_ACTION_PANEL, false );
    $("#CloseEditorButton").style.opacity = "1"
    $("#EditorMenu").SetHasClass("EditorOpen", true)
    ChangeColletion(0)
    UpdatePlayers()
}

GameEvents.Subscribe("meepo_spore_close_hero_editor", meepo_spore_close_hero_editor)

function meepo_spore_close_hero_editor()
{
    $.Schedule(1, function()
    {
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_TOP_TIMEOFDAY, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_TOP_HEROES, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_FLYOUT_SCOREBOARD, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_PREGAME_STRATEGYUI, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_ENDGAME, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_HERO_SELECTION_TEAMS, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_ACTION_MINIMAP, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_SHOP, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_ITEMS, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_QUICKBUY, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_COURIER, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_ACTION_PANEL, true );
    })
    $("#EditorMenu").SetHasClass("EditorOpen", false)
}

function UpdatePlayers(data)
{
    $("#PlayersList").RemoveAndDeleteChildren()
    let players_list = null
    if (data)
    {
        players_list = data
    }
    for ( let teamId of Game.GetAllTeamIDs() )
	{
        let teamPlayers = Game.GetPlayerIDsOnTeam( teamId );
        for ( let playerId of teamPlayers )
        {
            CreatePlayerReadyOrNot(playerId, players_list)
        }
    }
}

function CreatePlayerReadyOrNot(playerId, players_list)
{
    var playerInfo = Game.GetPlayerInfo(playerId);
    if (playerInfo) 
    {
        let player_panel_avatar = $.CreatePanel("Panel", $("#PlayersList"), "")
        player_panel_avatar.AddClass("player_panel_avatar")
        $.CreatePanel("DOTAAvatarImage", player_panel_avatar, "TopMmrAvatar", { style: "width:100%;height:100%;", class: "AvatarTopMmr", accountid: playerInfo.player_steamid });
        if (players_list && players_list[playerId])
        {
            player_panel_avatar.SetHasClass("IsReady", true)
        }
    }
}

GameEvents.Subscribe("meepo_spore_update_players", UpdatePlayers)

GameEvents.Subscribe("meepo_spore_update_dnk_timer", meepo_spore_update_dnk_timer)
function meepo_spore_update_dnk_timer(data)
{
    $("#DNKTimer").text = ConvertTimeMinutes(data.time)
}

GameEvents.Subscribe("meepo_spore_update_dnk_counter", meepo_spore_update_dnk_counter)
function meepo_spore_update_dnk_counter(data)
{
    CURRENT_DNK_COUNTER = data.dnk
    $("#DNKCounter").text = data.dnk
    DNKUpdater()
}

function DNKUpdater()
{
    for (let child of $("#ItemsList").Children())
    {
        if (child.item_name)
        {
            if (ITEMS_INFO_TABLE[child.item_name] && ITEMS_INFO_TABLE[child.item_name].price && CURRENT_DNK_COUNTER >= ITEMS_INFO_TABLE[child.item_name].price)
            {
                child.SetHasClass("NODNK", false)
            }
            else
            {
                child.SetHasClass("NODNK", true)
            }
        }
    }
}

GameEvents.Subscribe("meepo_spore_update_trash_can", UpdateTrashCan)

function UpdateTrashCan(data)
{
    $("#TrashCan").RemoveAndDeleteChildren()
    for (let value_id in data.list)
    {
        let item_data = data.list[value_id]
        TrashCanItem(item_data.index, item_data.item_name, item_data.has_attach)
    }
}

function TrashCanItem(index, item_name, is_attach)
{
    let trash_panel = $.CreatePanel("Panel", $("#TrashCan"), "")
    trash_panel.AddClass("TrashCanItem")
    SetHoverStats(trash_panel, item_name)

    let CollectionItemImage = $.CreatePanel("DOTAScenePanel", trash_panel, "CollectionItemImage", {map:"item_map", light:"light", camera:"camera", particleonly:"false"})
    CollectionItemImage.AddClass("CollectionItemImage")
    CollectionItemImage.hittest = true
    CollectionItemImage.SetUnit(item_name, "", true)

    let CrossItemCancel = $.CreatePanel("Image", trash_panel, "CrossItemCancel")
    CrossItemCancel.AddClass("CrossItemCancel")
    CrossItemCancel.SetPanelEvent("onactivate", function()
    {
        GameEvents.SendCustomGameEventToServer("SPORE_CANCEL_ITEM", {index : index})
    })
    trash_panel.SetHasClass("IsAttached", is_attach == 1)
}

function SetHoverStats(panel, item_name)
{
    panel.SetPanelEvent("onmouseover", () => 
    {
        $.DispatchEvent(
            "UIShowCustomLayoutParametersTooltip",
            panel,
            "shop_tooltip",
            "file://{resources}/layout/custom_game/shop_tooltip/shop_tooltip.xml",
            "item_name=" + item_name
        );
    });
    panel.SetPanelEvent("onmouseout", () => 
    {
        $.DispatchEvent("UIHideCustomLayoutTooltip", panel, "shop_tooltip");
    });
}

var PLAYER_ABILITIES_LIST = CustomNetTables.GetTableValue("player_abilities", "player_abilities_list_" + String(Game.GetLocalPlayerID()))
var PLAYER_ABILITIES_LIST_CURRENT = CustomNetTables.GetTableValue("player_abilities", "player_abilities_list_current_" + String(Game.GetLocalPlayerID()))

CustomNetTables.SubscribeNetTableListener( "player_abilities", UpdateTables );

function UpdateTables(table, key, data ) 
{
	if (table == "player_abilities") 
	{
		if (key == "player_abilities_list_" + String(Game.GetLocalPlayerID())) 
		{
            PLAYER_ABILITIES_LIST = data
		}
        if (key == "player_abilities_list_current_" + String(Game.GetLocalPlayerID())) 
		{
            PLAYER_ABILITIES_LIST_CURRENT = data
            UpdateAbilitiesPanels()
		}
	}
}

function UpdateAbilitiesPanels()
{
    $("#AbilitiesList").RemoveAndDeleteChildren()

    for (let i = 1; i <= 6; i++) 
    {
        let ability_panel = $.CreatePanel("Panel", $("#AbilitiesList"), "")
        ability_panel.AddClass("AbilityPanel")

        let AbilityButton = $.CreatePanel("Panel", ability_panel, "AbilityButton_Editor_" + i)
        AbilityButton.AddClass("AbilityButton")

        let AbilityImage = $.CreatePanel("DOTAAbilityImage", AbilityButton, "")
        AbilityImage.AddClass("AbilityImage")
        if (PLAYER_ABILITIES_LIST_CURRENT && PLAYER_ABILITIES_LIST_CURRENT[i])
        {
            AbilityImage.abilityname = PLAYER_ABILITIES_LIST_CURRENT[i]
        }

        let Panel_Full_Abilities = $.CreatePanel("Panel", AbilityButton, "")
        Panel_Full_Abilities.AddClass("Panel_Full_Abilities")

        ability_panel.SetPanelEvent("onactivate", function()
        {
            $.DispatchEvent( "DOTAHideAbilityTooltip", ability_panel );
            let contextMenu = $.CreatePanel( "ContextMenuScript", ability_panel, "" , {});
            contextMenu.GetContentsPanel().ability_index = i
            contextMenu.SetHasClass("ShowLeftArrowImage", true)
            contextMenu.GetContentsPanel().BLoadLayout( "file://{resources}/layout/custom_game/ability_selection_tooltp/ability_selection_tooltp.xml", false, false );
        })
    }
}

UpdateAbilitiesPanels() 