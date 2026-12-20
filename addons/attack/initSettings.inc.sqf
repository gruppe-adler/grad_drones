
[
    QGVAR(autocreateDemoBlocksWithSuicideWaypoints),
    "CHECKBOX",
    [LSTRING(autocreateDemoBlocksWithSuicideWaypoints_displayName), LSTRING(autocreateDemoBlocksWithSuicideWaypoints_description)],
    [LSTRING(GradDrones), LSTRING(subCategory)],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(lockOnRadius),
    "SLIDER",
    [LSTRING(lockOnRadius_displayName), LSTRING(lockOnRadius_description)],
    [LSTRING(GradDrones), LSTRING(subCategory)],
    [30, 200, 50, 0]
] call CBA_fnc_addSetting;

[
    QGVAR(lockOnRadiusTimeout),
    "SLIDER",
    [LSTRING(lockOnRadiusTimeout_displayName), LSTRING(lockOnRadiusTimeout_description)],
    [LSTRING(GradDrones), LSTRING(subCategory)],
    [30, 300, 60, 0]
] call CBA_fnc_addSetting;

[
    QGVAR(pullForceRatio),
    "SLIDER",
    [LSTRING(pullForceRatio_displayName), LSTRING(pullForceRatio_description)],
    [LSTRING(GradDrones), LSTRING(subCategory)],
    [0.1, 1, 0.3, 2]
] call CBA_fnc_addSetting;

[
    QGVAR(visualContactLostTimeout),
    "SLIDER",
    [LSTRING(visualContactLostTimeout_displayName), LSTRING(visualContactLostTimeout_description)],
    [LSTRING(GradDrones), LSTRING(subCategory)],
    [0.2, 10, 3, 1]
] call CBA_fnc_addSetting;
