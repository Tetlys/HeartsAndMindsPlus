
/* ----------------------------------------------------------------------------
Function: tet_ui_showintel

Description:
    

Parameters:


Returns:

Examples:
    (begin example)
        _result = [] call tet_ui_showintel;
    (end)

Author:
    Brody

---------------------------------------------------------------------------- */


		private _tet_enemy_multiplier = (1.5 - ((count btc_hideouts / btc_hideout_n) * 0.5 )) max 1 min 1.5;

		private _progress = VictoryPercentage;
		private _remaining = count btc_hideouts;
		private _multiplier = _tet_enemy_multiplier;
		private _rep = btc_global_reputation_known;

		private _repColor = "#FFFFFF";

		if (_rep isEqualType 0) then {
			if (_rep > 0) then {_repColor = "#80D680"};
			if (_rep < 0) then {_repColor = "#FF6666"};
			_rep = _rep toFixed 2;
		};

		if (_progress < 0 || _remaining < 0 || _multiplier < 0) exitWith {
			hintSilent "Waiting for campaign data...";
		};

		hintSilent parseText format [
			"<t size='1.5' color='#A6C68A'>COMMAND INTELLIGENCE</t><br/><br/>Campaign Completion:<br/><t size='2' color='#80D680'>%1%2</t><br/><br/>Enemy Hideouts Remaining:<br/><t size='2' color='#FF6666'>%3</t><br/><br/>Enemy Hideout Multiplier:<br/><t size='2' color='#E3BD68'>%4x</t><br/><br/>Last Reported Reputation:<br/><t size='2' color='%6'>%5</t>",
			round _progress,
			"%",
			_remaining,
			_multiplier toFixed 2,
			_rep toFixed 1,
			_repColor
		];

			[] spawn
			{
				sleep 10;
				[] call tet_ui_closeintel;
			};

