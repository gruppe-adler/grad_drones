#include "script_component.hpp"


// list of suicide drones and their targets
// format: [[_drone, _target]];
GVAR(SuicideDrones) = [];
publicVariable QGVAR(SuicideDrones);


// trigger explosive charge, when drone dies
["UAV_01_base_F", "init",{
    params ["_drone"];
	_drone addMPEventHandler ["MPKilled", {		// when drone dies...
		params ["_drone", "_killer", "_instigator", "_useEffects"];
		{ _x setDamage 1; } forEach (attachedObjects _drone);	// ...trigger explosive charge
	}];
}, true, [], true] call CBA_fnc_addClassEventHandler;


if (!hasInterface) exitWith {};


// garbage collector for dead drones/targets
[{	
	private _filterCode = { 
		_x params ["_drone"]; 
		private _target = _drone getVariable ["suicideTarget", objNull];
		(!alive _drone) || { !alive _target }; 
	};
	private _elementsWithDeadMembers = GVAR(SuicideDrones) select _filterCode;
	GVAR(SuicideDrones) = GVAR(SuicideDrones) - _elementsWithDeadMembers;
	publicVariable QGVAR(SuicideDrones);
}, 5] call CBA_fnc_addPerFrameHandler;


// draw red line between suicide drone and its target (and react to waypoints being edited)
["zen_curatorDisplayLoaded", {	// wait for player to open Zeus for the 1st time as we need to check if zeus, and we cannot do that at mission time 0 due to race-condition
	
	// draw in 3D space
	addMissionEventHandler ["Draw3D", {
		if (isNull curatorCamera) exitWith {};	// only draw when in Zeus mode
		{
			_x params ["_drone"];
			private _target = _drone getVariable ["suicideTarget", objNull];
			if !(isNull _target) then {
				drawLine3D [ASLToAGL getPosASL _drone, ASLToAGL getPosASL _target, [1,0.1,0,1] /* orange */, 10];
			};
		} forEach GVAR(SuicideDrones);
	}];


	// draw on map (2D space)
	[{!isNull (findDisplay 312 displayCtrl 50)}, {
		private _map = findDisplay 312 displayCtrl 50;
		diag_log format ["grad_drones_attack:XEH_postInit.sqf: Curator map object is '%1'", _map];
		_map ctrlAddEventHandler ["Draw", toString {
			private _map = (_this#0);
			{
				_x params ["_drone"];
				private _target = _drone getVariable ["suicideTarget", objNull];
				if !(isNull _target) then {
					_map drawLine [getPos _drone, getPos _target, [1,0.47,0,1] /* orange */, 8];
				};
			} forEach GVAR(SuicideDrones);
		}];	
		diag_log "grad_drones_attack:XEH_postInit.sqf: Registered draw handler for suicide drone targets on Zeus map";
	}, nil, 
	// timeout time and code
	5, 
	{ diag_log "grad_drones_attack:XEH_postInit.sqf: Couldn't register draw handler for suicide drone targets on Zeus map" }
	] call CBA_fnc_waitUntilAndExecute;

	// react to DESTROY waypoints being placed on enemy units
	(getAssignedCuratorLogic player) addEventHandler ["CuratorWaypointPlaced", {
		params ["_curator", "_group", "_waypointID"];

		if ((waypointType [_group, _waypointID]) isEqualTo "DESTROY") then {

			[{	// condition code
				params ["_group", "_waypointID"];
				_waypointID == currentWaypoint _group;
			}, 
			{
				params ["_group", "_waypointID"];
				private _target = waypointAttachedVehicle [_group, _waypointID];
				{
					private _drone = _x;			
					[_drone, _target] call FUNC(attackTarget);
				} forEach (assignedVehicles _group);
			}, 
			[_group, _waypointID],
			GVAR(lockOnRadiusTimeout), 
			{
				params ["_group", "_waypointID"];
				["zen_common_showMessage", [format ["Suicide waypoint not reached before timeout of %1 seconds", GVAR(lockOnRadiusTimeout)]], allCurators] call CBA_fnc_targetEvent;	// send message to all curators
				deleteWaypoint [_group, _waypointID];
			}
			] call CBA_fnc_waitUntilAndExecute;
		};
	}];

	// remember which waypoint was last selected by Zeus
	(getAssignedCuratorLogic player) addEventHandler ["CuratorWaypointSelectionChanged", {
		params ["_curator", "_group", "_waypointID"];

	}];

	// move circle when suicide waypoint moves
	(getAssignedCuratorLogic player) addEventHandler ["CuratorWaypointEdited", {
		params ["_curator", "_group", "_waypointID"];

		private _movedWaypoint = [_group,_waypointID];
		private _LockOnCircles = _group getVariable ["LockOnCircles", []];
		{
			private _circleCenter = objectFromNetId _x;
			private _waypoint = _circleCenter getVariable ["LockOnTriggerWaypoint", objNull];
			if (_waypoint isEqualTo _movedWaypoint) then {
				_circleCenter setPos (getWPPos _waypoint);	// will implicitly move the lock-on circle
				private _lockOnTriggerCircleMarker = _circleCenter getVariable ["LockOnTriggerCircleMarkerName", ""];
				_lockOnTriggerCircleMarker setMarkerPos (getWPPos _waypoint);	// move 2D circle on map
			};
		} forEach _LockOnCircles;
	}];

	// react to Zeus deleting waypoints
	(getAssignedCuratorLogic player) addEventHandler ["CuratorWaypointDeleted", {
		params ["_curator", "_group", "_waypointID"];

		private _deletedWaypoint = [_group,_waypointID];
		private _LockOnCircles = _group getVariable ["LockOnCircles", []];
		{
			private _circleCenter = objectFromNetId _x;
			private _waypoint = _circleCenter getVariable ["LockOnTriggerWaypoint", objNull];
			private _shallDelete = (_waypoint isEqualTo _deletedWaypoint) || !(_waypoint in (waypoints _group));
			if (_shallDelete) then {
				[_circleCenter] call FUNC(deleteLockOnCircle);	// remove lock-on circle
			};			
		} forEach _LockOnCircles;
	}];

    [_thisType, _thisId] call CBA_fnc_removeEventHandler;	// remove event immediately
}] call CBA_fnc_addEventHandlerArgs;



// check if LXWS (Western Sahara cDLC) is loaded
private _lxWSConfig = configFile >> "CfgPatches" >> "data_f_lxWS";
GVAR(hasLXWS) = isClass(_lxWSConfig);



// ACE menu with Zeus utilities
private _prepareDemolitionDroneAction = ["prepareDemolitinDrone","Prepare Demolition Drone","\A3\ui_f\data\igui\cfg\simpleTasks\types\destroy_ca.paa",{ { _x call FUNC(prepareDemolitionDrone); } forEach curatorSelected#0; },{"UAV_01_base_F" call EFUNC(util,curatorSelectedIsKindOf);}] call ace_interact_menu_fnc_createAction;
[["ACE_ZeusActions"], _prepareDemolitionDroneAction] call ace_interact_menu_fnc_addActionToZeus;

private _spawnDroneSwarmAction = ["spawnDroneSwarm","Spawn Drone Swarm","\a3\ui_f_curator\data\CfgMPGameTypes\zgm_ca.paa",{},{"UAV_01_base_F" call EFUNC(util,curatorSelectedIsKindOf);}] call ace_interact_menu_fnc_createAction;
[["ACE_ZeusActions"], _spawnDroneSwarmAction] call ace_interact_menu_fnc_addActionToZeus;
private _spawn2DronesAction = ["spawn2Drones","2 Drones","",{ { for "_i" from 1 to 2 do { [_x] call FUNC(spawnDroneSwarm); } } forEach curatorSelected#0; },{"UAV_01_base_F" call EFUNC(util,curatorSelectedIsKindOf);}] call ace_interact_menu_fnc_createAction;
[["ACE_ZeusActions", "spawnDroneSwarm"], _spawn2DronesAction] call ace_interact_menu_fnc_addActionToZeus;
private _spawn4DronesAction = ["spawn4Drones","4 Drones","",{ { for "_i" from 1 to 4 do { [_x] call FUNC(spawnDroneSwarm); } } forEach curatorSelected#0; },{"UAV_01_base_F" call EFUNC(util,curatorSelectedIsKindOf);}] call ace_interact_menu_fnc_createAction;
[["ACE_ZeusActions", "spawnDroneSwarm"], _spawn4DronesAction] call ace_interact_menu_fnc_addActionToZeus;
private _spawn8DronesAction = ["spawn8Drones","8 Drones","",{ { for "_i" from 1 to 8 do { [_x] call FUNC(spawnDroneSwarm); } } forEach curatorSelected#0; },{"UAV_01_base_F" call EFUNC(util,curatorSelectedIsKindOf);}] call ace_interact_menu_fnc_createAction;
[["ACE_ZeusActions", "spawnDroneSwarm"], _spawn8DronesAction] call ace_interact_menu_fnc_addActionToZeus;

if (GVAR(hasLXWS)) then {
	private _prepareSniperDroneAction = ["prepareSniperDrone","Prepare Sniper Drone","\lxWS\air_f_lxWS\Data\UI\UAV_02_CA.paa",{ { _x call FUNC(prepareSniperDrone); } forEach curatorSelected#0; },{"UAV_02_Base_lxWS" call EFUNC(util,curatorSelectedIsKindOf);}] call ace_interact_menu_fnc_createAction;
	[["ACE_ZeusActions"], _prepareSniperDroneAction] call ace_interact_menu_fnc_addActionToZeus;
};

private _makeSuicideWaypointAction = ["makeSuicideWaypoint","Make Suicide Waypoint","\a3\ui_f_curator\data\CfgWrapperUI\Cursors\curatorMoveIn_ca.paa",{ { _x call FUNC(makeSuicideWaypoint); } forEach curatorSelected#2; },{ true /* define condition */}] call ace_interact_menu_fnc_createAction;
[["ACE_ZeusActions", "ZeusWaypoints"], _makeSuicideWaypointAction] call ace_interact_menu_fnc_addActionToZeus;

// allow Zeus to add demolition charges to drones from the pilot seat
private _prepareDemolitionDroneFromPilotSeatAction = ["prepareDemolitionDroneFromPilotSeat","Prepare Demolition Drone","\A3\ui_f\data\igui\cfg\simpleTasks\types\destroy_ca.paa", { (vehicle remoteControlled player) call FUNC(prepareDemolitionDrone);  },{ !isNull (getAssignedCuratorLogic player) && { ((attachedObjects vehicle remoteControlled player) select { (typeOf _x) in ["ModuleExplosive_DemoCharge_F", "DemoCharge_Remote_Ammo"] }) isEqualTo [] } }] call ace_interact_menu_fnc_createAction;
["UAV_01_base_F", 1, ["ACE_SelfActions"], _prepareDemolitionDroneFromPilotSeatAction, true] call ace_interact_menu_fnc_addActionToClass;

// allow Pilot to detonate attached demolition charges
private _detonateDroneAction = ["detonateDrone","Detonate Drone","\A3\ui_f\data\igui\cfg\simpleTasks\types\destroy_ca.paa", { (vehicle remoteControlled player) setDamage 1;  },{ ((attachedObjects vehicle remoteControlled player) select { (typeOf _x) in ["ModuleExplosive_DemoCharge_F", "DemoCharge_Remote_Ammo"] }) isNotEqualTo [] }] call ace_interact_menu_fnc_createAction;
 ["UAV_01_base_F", 1, ["ACE_SelfActions"], _detonateDroneAction, true] call ace_interact_menu_fnc_addActionToClass;
