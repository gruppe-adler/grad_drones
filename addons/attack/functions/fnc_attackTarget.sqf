#include "..\script_component.hpp"
/*/////////////////////////////////////////////////
Author: Bernhard
			   
File: fnc_attackTarget.sqf
Parameters: _drone	- drone that shall attack
 			_target	- target that shall be attacked by the drone

Return: none

Example:
	[_drone, _target] call grad_drones_attack_fnc_attackTarget;

*///////////////////////////////////////////////

params ["_drone", "_target"];


// plausibility check
if ( (!alive _drone) || { !alive _target } ) exitWith {
	diag_log "grad_drones_attack:fnc_attackTarget.sqf: Either drone or target not alive. Aborting function.";
};


_drone setVariable ["suicideTarget", _target, true];


// maintain list of drones with targets
GVAR(SuicideDrones) pushBack _drone;
publicVariable QGVAR(SuicideDrones);	


// kill drone once it collides with the target
_drone addEventHandler ["EpeContactStart", {
	params ["_drone", "_collisionObject", "_selection1", "_selection2", "_force", "_reactForce", "_worldPos"];
	private _target = _drone getVariable ["suicideTarget", objNull];
	if (_target == _collisionObject) then {
		_drone setDamage 1;
	};		
}];	


// prepare demolition blocks (if so configured)
if (GVAR(autocreateDemoBlocksWithSuicideWaypoints)) then {
	_drone call FUNC(prepareDemolitionDrone);
};


// add loop to lock on to target (inspired by Drongo's work but heavily modified)
private _isInfantry = _target isKindOf "CAManBase";
[{
	params ["_args", "_handle"];
	_args params ["_drone", "_isInfantry"];

	private _target = _drone getVariable ["suicideTarget", objNull];

	if ((!alive _drone) || { !alive _target } ) then {
		if (!alive _target) then {
			["zen_common_showMessage", ["Lost contact with target"], allCurators] call CBA_fnc_targetEvent;	// send message to all curators
		};
		_drone setVariable ["suicideTarget", objNull, true];
		[_handle] call CBA_fnc_removePerFrameHandler;	// exit loop
	};

	// add a pull force from drone towards the target
	private _forwardVector = vectorNormalized ((getPos _target) vectorDiff (getPos _drone));
	private _pullForce = _forwardVector vectorMultiply (GVAR(pullForceRatio) * getMass _drone);
	_drone addForce [_pullForce, [0,0,0]];

	// detonate early on infantry targets (collision would take to long and looks silly)
	if (_isInfantry && { (_drone distance2D _target) < 1 } ) then { _drone setDamage 1; };

	// check line-of-sight to target
	private _targetVisible = [_drone, _target] call FUNC(targetVisible);	
	if (!_targetVisible) then {
		[	{	// condition
				private _target = _this getVariable ["suicideTarget", objNull];
				[_this, _target] call FUNC(targetVisible);	// check if target re-appears
			}, 
			{ /* no reaction if it re-appears */ }, 
			_drone,	// parameter 
			GVAR(visualContactLostTimeout), 	// timeout in seconds
			{	// timeout code						
				// If target is not visible for the entire timeout, the target lock is broken. 
				// This makes hiding behind obstacles an effective countermeasures.
				_this setVariable ["suicideTarget", objNull, true];
				diag_log format ["grad_drones_attack:fnc_attackTarget.sqf: Visual contact lost with target for %1s. Breaking target lock.", GVAR(visualContactLostTimeout)];
			}	
		] call CBA_fnc_waitUntilAndExecute;
	};

}, 0, [_drone, _isInfantry]] call CBA_fnc_addPerFrameHandler;
