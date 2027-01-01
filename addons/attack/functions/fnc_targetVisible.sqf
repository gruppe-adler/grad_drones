/*/////////////////////////////////////////////////
Author: Bernhard
			   
File: fnc_targetVisible.sqf

Parameters: _drone  - drone object
			_target - target object

Return: true if target is visible from drone, false otherwise

Example:
	[_drone, _target] call grad_drones_attack_fnc_targetVisible;

*///////////////////////////////////////////////

params ["_drone", "_target"];


private _topOfTarget = [];
if ( _target isKindOf "CAManBase") then { 
	_topOfTarget = eyePos _target;	// return eyePos for infantry targets
} else {
	private _bottomOfModel = getPosASL _target; 
	private _bbr = boundingBoxReal [_target, "ViewGeometry"];
	private _heightOfModel = _bbr#1#2 - _bbr#0#2;
	_topOfTarget = _bottomOfModel vectorAdd [0,0, _heightOfModel];	// return top of model for non-infantry targets
};

private _LOD = ["VIEW", "IFIRE"] select (_target isKindOf "UAV_01_base_F");	// use IFIRE for AR-2 Darter drones, VIEW for all other targets
private _ret = [objNull, _LOD] checkVisibility [getPosASL _drone, _topOfTarget] != 0;

_ret;
