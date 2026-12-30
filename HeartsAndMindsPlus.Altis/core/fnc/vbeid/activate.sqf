
/*
    Function: btc_vbeid_fnc_activate

    VBEID - Activation
    Makes the parked vehicle chase a nearby player.

    Parameters:
        _vehicle - VBEID vehicle to activate. [Object]
        _target - Player to target. [Object]

    Returns:
        Nothing.

    Examples:
        [_vehicle, player] call btc_vbeid_fnc_activate;
*/

params [
    ["_vehicle", objNull, [objNull]],
    ["_target", objNull, [objNull]]
];

if (!isServer) exitWith {};
if (isNull _vehicle || {isNull _target}) exitWith {};
if (!alive _vehicle || {!alive _target}) exitWith {};

private _driver = driver _vehicle;
if (isNull _driver || {!alive _driver}) exitWith {};

_vehicle setVariable ["btc_vbeid_active", true, true];
_vehicle engineOn true;

private _group = group _driver;
_group setBehaviour "CARELESS";
_group setSpeedMode "FULL";

_vehicle forceFlagTexture "\A3\Data_F\Flags\flag_CSAT_CO.paa";


private _targetPos = getPosATL _target;
_driver doMove _targetPos;

[_vehicle, _driver, _targetPos] spawn {
    params ["_vehicle", "_driver", "_targetPos"];

    waitUntil {
        sleep 1;
        isNull _vehicle ||
        {!alive _vehicle} ||
        {isNull _driver} ||
        {!alive _driver} ||
        {_vehicle distance2D _targetPos <= 30}
    };

    if (
        isNull _vehicle ||
        {!alive _vehicle} ||
        {isNull _driver} ||
        {!alive _driver}
    ) exitWith {};

    private _players = allPlayers select {
        alive _x &&
        {side group _x isEqualTo btc_player_side} &&
        {!captive _x} &&
        {_x distance _vehicle <= 30}
    };

    if (_players isNotEqualTo []) then {
        [_driver] call btc_ied_fnc_suicider_active;
    } else {
        _vehicle setVariable ["btc_vbeid_active", false, true];
    };
};
