#include "..\script_component.hpp"
/*/////////////////////////////////////////////////
Author: Bernhard
			   
File: fnc_prepareSniperDrone.sqf
Parameters: drone to prepare for sniping
Return: none

Example:
	_this call grad_drones_attack_fnc_prepareSniperDrone;  // in drone's Execute field

*///////////////////////////////////////////////

params ["_drone"];


private _validDroneTypes = "UAV_02_Base_lxWS";
if !(_drone isKindOf _validDroneTypes) exitWith {
	diag_log format ["grad_drones_attack:fnc_prepareSniperDrone.sqf: Only drones of type '%1' are supported, but '%2' was given.", _validDroneTypes, typeOf _drone];
};


[_drone,"SetWeapon",["srifle_GM6_ghex_F","","","",["5Rnd_127x108_APDS_Mag",5],[],""]] call lxws_fnc_droneWeapon;
