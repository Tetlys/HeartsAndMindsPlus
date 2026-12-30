
/* ----------------------------------------------------------------------------
Function: btc_city_fnc_init

Description:
    Create cities all over the map and store those properties.

Parameters:
    _density_of_occupiedCity - Density of occupied city. [Number]

Returns:

Examples:
    (begin example)
        [] call btc_city_fnc_init;
    (end)

Author:
    Giallustio

---------------------------------------------------------------------------- */

params [
    ["_density_of_occupiedCity", btc_p_density_of_occupiedCity, [0]]
];

private _locations = configfile >> "cfgworlds" >> worldname >> "names";

//MAP CONFIG - Remove unwanted objective types
private _citiesType = ["NameVillage", "NameCity", "NameCityCapital", "NameLocal", "Hill", "Airport", "VegetationFir", "Strategic", "BorderCrossing", "VegetationBroadleaf", "StrongpointArea", "ViewPoint"]; // , "VegetationVineyard", 
if (btc_p_sea) then {_citiesType pushBack "NameMarine";};

private _minimumSpacing = 400;
private _defaultCachingRadius = 125;

private _radiusByType = createHashMapFromArray [
    ["Hill", 125],
    ["NameLocal", 150],
    ["BorderCrossing", 175],
    ["NameVillage", 200],
    ["NameMarine", 200],
    ["StrongpointArea", 250],
    ["Strategic", 250],
    ["NameCity", 350],
    ["Airport", 400],
    ["NameCityCapital", 500]
];

private _priorityByType = createHashMapFromArray [
    ["Airport", 1],
    ["NameCityCapital", 1],
    ["Strategic", 2],
    ["StrongpointArea", 2],
    ["NameCity", 3],
    ["BorderCrossing", 3],
    ["NameVillage", 4],
    ["NameMarine", 5],
    ["NameLocal", 6],
    ["Hill", 6]
];

private _candidates = [];

btc_city_all = createHashMap;
for "_id" from 0 to (count _locations - 1) do {
    private _current = _locations select _id;

    private _type = getText (_current >> "type");

    if (_type in _citiesType) then {
        private _position = getArray (_current >> "position");
        if (
            surfaceIsWater _position &&
            {_type isNotEqualTo "NameMarine"} &&
            {getTerrainHeightASL _position < - 1}
        ) then {
            private _church = nearestTerrainObjects [_position, ["CHURCH"], 470];
            if (_church isEqualTo []) then {
                private _area = 50;
                for "_i" from 0 to 3 do {
                    private _new_position = [_position, 0, _area, 0.5, 0, -1, 0] call BIS_fnc_findSafePos;
                    if (count _new_position isEqualTo 2) exitWith {
                        _position = _new_position;
                    };
                    _area = _area * 2;
                };
            } else {
                _position = getPos (_church select 0);
            };
        }; 
        private _name = getText(_current >> "name");

        if (btc_city_blacklist find _name >= 0) exitWith {};

        
        //if you want a safe area
        if ((getMarkerPos "btc_base") inArea [_position, 500, 500, 0, false]) exitWith {};
        

        private _cachingRadius = _radiusByType getOrDefault [
            _type,
            _defaultCachingRadius
        ];
        private _priority = _priorityByType getOrDefault [_type, 6];

        _candidates pushBack [
            _priority,
            configName _current,
            _name,
            _type,
            _position,
            _cachingRadius,
            _id
        ];
    };
};

_candidates = [
    _candidates,
    [],
    {
        format ["%1|%2", _x select 0, _x select 1]
    },
    "ASCEND"
] call BIS_fnc_sortBy;

private _accepted = [];
private _rejected = [];

{
    private _candidate = _x;
    private _position = _candidate select 4;

    private _nearestAccepted = [];
    private _nearestDistance = 999999;

    {
        private _acceptedPosition = _x select 4;
        private _distance = _position distance2D _acceptedPosition;

        if (_distance < _nearestDistance) then {
            _nearestDistance = _distance;
            _nearestAccepted = _x;
        };
    } forEach _accepted;

    if (_nearestDistance < _minimumSpacing) then {
        _rejected pushBack [
            _candidate,
            _nearestAccepted,
            _nearestDistance
        ];
    } else {
        _accepted pushBack _candidate;
    };
} forEach _candidates;

if (btc_debug) then {
    {
        private _candidate = _x select 0;
        private _nearestAccepted = _x select 1;
        private _nearestDistance = round (_x select 2);

        private _marker = createMarker [
            format ["btc_city_rejected_%1", _candidate select 6],
            _candidate select 4
        ];

        _marker setMarkerType "mil_dot";
        _marker setMarkerColor "ColorRed";
        _marker setMarkerText format [
            "REJECTED: %1 (%2) - too close to %3 (%4m)",
            _candidate select 2,
            _candidate select 3,
            _nearestAccepted select 2,
            _nearestDistance
        ];
    } forEach _rejected;
};

{
    [
        _x select 4,
        _x select 3,
        _x select 2,
        _x select 5,
        false,
        _x select 6
    ] call btc_city_fnc_create;
} forEach _accepted;


private _cities = values btc_city_all;
[_cities, true] call CBA_fnc_shuffle;
private _numberOfCity = round ((count _cities) * _density_of_occupiedCity);
{
    _x setVariable ["occupied", true];
    if (btc_debug) then {
        (format ["loc_%1", _x getVariable "id"]) setMarkerColor "colorRed";
    };
} forEach (_cities select [0, _numberOfCity]);


if !(isNil "btc_custom_loc") then {
    {_x call btc_city_fnc_create;} forEach btc_custom_loc;
};
