[Gruppe Adler Drones on Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3859262017)

# What is it?

**Gruppe Adler Drones** enhances on the Vanilla Arma drones and its 2035 assets. 

It intends to bring the capability of drones closer to those of our current real-life drone age.

<img src="./pics/grad_drones.jpg" width="300">


# What does it do?
For starters it mostly modifies the AR-2 Darter drones.

- The `sound` sub-module (should better be called `config`)
  - makes the **noise emitted by a Darter much louder**
  - **increases the max speed for Darter** (AI up to 180 km/h; players up to 190 km/h)
- The `attack` sub-module 
  - provides Zeuses and scripters with the ability to create
    - **demolition drones** (using attached explosive charges) - see [demo video](https://youtu.be/kKFMwT_JN5U)
    - **drone swarms** - see [demo video](https://youtu.be/0oPV-OVsc8U)
    - **suicide waypoints** - see [demo video](https://youtu.be/0oPV-OVsc8U)
      - When those are reached, drones lock onto visible targets and steer themselves into them.
  - makes **explosive charges** attached to drones (e.g. by players) **explode on impact** - see [demo video](https://youtu.be/kKFMwT_JN5U)
    - explosion can also be triggered manually from the pilot seat (via [ACE action](https://ace3.acemod.org/wiki/feature/interaction)) - see [demo video](https://youtu.be/klsaiJqxdhQ)
      - in addition Zeuses can attach an explosive charge from the pilot seat (via [ACE action](https://ace3.acemod.org/wiki/feature/interaction))
    - see [wiki page on explosive triggers](https://github.com/gruppe-adler/grad_drones/wiki/trigger-ACE_Explosives-on-impact) for necessary steps as a player
  - allows to equip an [AP-5 Bustard](https://armedassault.fandom.com/wiki/AP-5_Bustard_(Western_Sahara)) with a sniper rifle (via [ACE Zeus action](https://ace3.acemod.org/wiki/feature/interaction))
    - [Western Sahara cDLC](https://store.steampowered.com/app/1681170) required for this feature to be used
    - only 1x hard-coded sniper rifle at the moment; needs to be extended
- The `uav_link` sub-module causes the drone **video signal to deteriorate** with distance (when using the UAVTerminal).


# Known issues
- Attacking targets on ships with suicide waypoints does not always work. Vanilla drones then resist the pull force to well and might never crash into the target.
- Smoke (incl. [Splendid Smoke](https://steamcommunity.com/sharedfiles/filedetails/?id=770418577)) is not effective as a countermeasure to hide from drones.


# Contribution
Suggestions and PRs are welcome. 
