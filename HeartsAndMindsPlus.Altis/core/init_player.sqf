btc_map_mapIllumination = ace_map_mapIllumination;
if !(isNil "btc_custom_loc") then {
    {
        _x params ["_pos", "_cityType", "_cityName", "_radius"];
        private _location = createLocation [_cityType, _pos, _radius, _radius];
        //_location setText _cityName;
    } forEach btc_custom_loc;
};
btc_intro_done = [] spawn btc_respawn_fnc_intro;
[] call btc_int_fnc_shortcuts;
[] call btc_lift_fnc_shortcuts;
[] remoteExecCall ["tet_fortify_progress", [2]];

[{!isNull player}, {

    [] call compileScript ["core\doc.sqf"];
    execVM "core\fnc\common\empty_vehicles_marker.sqf";
    
    btc_respawn_marker setMarkerPosLocal player;
    player addRating 9999;

    //PERMISSIONS
    player addEventHandler ["GetInMan", {[_this select 2] call tet_perms;}];
    player addEventHandler ["SeatSwitchedMan", {[_this select 2] call tet_perms;}];

    //UI
    [player] call tet_ui_init;

    // ACTIONS
    [player] call btc_eh_fnc_player;

    // ARSNEAL SCRIPTS
    private _arsenal_trait = player call btc_arsenal_fnc_trait;
    if (btc_p_arsenal_Restrict isEqualTo 3) then {
        [_arsenal_trait select 1] call btc_arsenal_fnc_weaponsFilter;
    };
    [] call btc_int_fnc_add_actions;

    if (player getVariable ["interpreter", false]) then {
        player createDiarySubject ["btc_diarylog", localize "STR_BTC_HAM_CON_INFO_ASKHIDEOUT_DIARYLOG", '\A3\ui_f\data\igui\cfg\simpleTasks\types\talk_ca.paa'];
    };

    switch (btc_p_autoloadout) do {
        case 1: {
            player setUnitLoadout ([_arsenal_trait select 0] call btc_arsenal_fnc_loadout);
        };
        case 2: {
            removeAllWeapons player;
        };
        default {
        };
    };

    [] call btc_respawn_fnc_screen;

    if (btc_debug) then {
        addMissionEventHandler ["MapSingleClick", {
            params ["_units", "_pos", "_alt", "_shift"];
            if (
                alive player &&
                !_alt &&
                !_shift
            ) then {
                vehicle player setPos _pos;
            };
        }];
        player allowDamage false;

        [{!isNull (findDisplay 12)}, {
            ((findDisplay 12) displayCtrl 51) ctrlAddEventHandler ["Draw", btc_debug_fnc_marker];
        }] call CBA_fnc_waitUntilAndExecute;
    };

    // PLAYER HUD
    [] spawn {

        // Wait for the mission display
        waitUntil {
            !isNull (uiNamespace getVariable ["RscDisplayMission", displayNull])
        };

        // Get the display and create the HUD control once
        private _myDisplay = uiNamespace getVariable ["RscDisplayMission", displayNull];

        if (isNull _myDisplay) exitWith {};

        private _myHudControl = _myDisplay ctrlCreate ["RscText", 69420];

        _myHudControl ctrlSetFont "PuristaSemiBold";
        _myHudControl ctrlSetTextColor [1,1,1,1];
        _myHudControl ctrlSetShadow 2;

        // HUD POSITION
        private _hudX = safeZoneX + 0.36 * safeZoneW;
        private _hudY = safeZoneY;
        private _hudW = safeZoneW * 0.5;
        private _hudH = safeZoneH / 40;

        _myHudControl ctrlSetPosition [_hudX, _hudY, _hudW, _hudH];
        _myHudControl ctrlCommit 0;

        // HUD UPDATE LOOP
        while {!isNull _myHudControl} do {

            // Current Fortify Budget
            private _myNumber = [west] call acex_fortify_fnc_getBudget;

            // Current Online Players
            private _CurrentPlayers = {
                isPlayer _x
            } count allUnits;

            // Current Respawn Tickets
            private _respawnTickets = [player, nil, true] call BIS_fnc_respawnTickets;

            // IF NOT USING TICKETS USE THE FOLLOWING:

            // _myHudControl ctrlSetText format ["Online Players : %2 | Current Funds : $%1", _myNumber, _CurrentPlayers];
            // _hudX = safeZoneX + 0.4 * safeZoneW;
            // _hudY = safeZoneY;
            // _hudW = safeZoneW * 0.4;
            // _hudH = safeZoneH / 40;

            // END

            // IF USING TICKETS USE THE FOLLOWING:

            _myHudControl ctrlSetText format [
                "Online Players : %1 | Current Funds : $%2 | Player Tickets : %3",
                _CurrentPlayers,
                _myNumber,
                _respawnTickets
            ];

            // END

            // SLEEP - CHANGE TO 15/30/60
            sleep 5;
        };
    };


}] call CBA_fnc_waitUntilAndExecute;


