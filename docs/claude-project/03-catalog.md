# Voidwatch catalog

_Exported from the live Voidwatch TacNET database on 2027-01-01. Knight classes, armor, the items knights can take, enemy factions and units, spawn rules and the game settings. The app is the source of truth: if this file and the app disagree, the app wins._


## Game settings

| Setting | Value | Meaning |
|---|---|---|
| COMBO_WEAPONS_PER_SLOT | 2 | How many COMBO weapons can share one weapon slot. |
| ELITE_THREAT_COST | 5 | Threat cost at which a unit is elite (3 AP by default). |
| FREE_WEAPON_SWAPS | 1 | Weapon swaps per game that cost nothing; later swaps cost an action (cost TBD). |
| KNIGHT_AP | 3 | Action points for every knight. |
| KNIGHT_OVERWATCH_TOKENS | 2 | OVERWATCH tokens a knight gains from the OVERWATCH action. |
| SQUAD_MAX_KNIGHTS | 12 | Most knights in a squad. |
| SQUAD_MIN_KNIGHTS | 2 | Fewest knights in a squad. |
| THREAT_PER_KNIGHT | 4 | Suggested threat budget per knight on the table (PT#1 baseline). |
| UNIT_DEFAULT_AP | 2 | Action points for a threat unit with no AP set. |
| UNIT_OVERWATCH_TOKENS | 1 | OVERWATCH tokens any other model gains from the OVERWATCH action. |

## Knight classes

| Class | Base wounds | Bonus attribute |
|---|---|---|
| Gunfighter | 4 | BOD |
| Close Assault | 6 | BOD |
| Scout | 4 | MND |
| Guardian | 6 | BOD |
| Sharpshooter | 4 | BOD |
| Heavy Gunner | 5 | WIL |
| Engineer | 4 | MND |
| Warlock | 5 | MND |
| Medic | 4 | WIL |
| Zealot | 6 | WIL |
| Commander | 6 | WIL |

## Armor (sets a knight's attributes)

| Armor | SPD | BOD | MND | WIL | SIG | ARM | Wounds | Keyword | Traits | Classes |
|---|---|---|---|---|---|---|---|---|---|---|
| Recon | 8 | 5 | 7 | 6 | 5 | 1 | 2 | RECON | INTERACT ADVANTAGE 1, STEALTH, UPRIGHT | Close Assault, Scout, Sharpshooter, Warlock, Medic, Commander |
| Reinforced | 6 | 6 | 6 | 6 | 7 | 2 | 3 | REINFORCED | INDOMITABLE, INTERACT DISADVANTAGE 1, UPRIGHT | Gunfighter, Close Assault, Heavy Gunner, Medic, Zealot, Commander |
| Tactical | 7 | 6 | 6 | 6 | 6 | 2 | 3 | TACTICAL | UPRIGHT | Gunfighter, Close Assault, Guardian, Engineer, Warlock, Medic, Zealot, Commander |
| Breacher | 5 | 7 | 5 | 6 | 8 | 3 | 4 | BREACHER | INDOMITABLE, INTERACT DISADVANTAGE 2, UPRIGHT | Gunfighter, Close Assault, Guardian, Heavy Gunner, Warlock, Medic, Zealot, Commander |

## Powers

| Name | Type | STRAIN | SUSTAIN | Contest | Who can use it | Effect |
|---|---|---|---|---|---|---|
| Aegis | Creed | 2 | Yes |  | VOIDWATCH (WILL) | Friendly models within 8" treat their ARM as 1 higher. |
| Empowered by Purity | Creed | 2 | Yes |  | VOIDWATCH (WILL) | Friendly models within 8" cannot gain PINNED or STUNNED tokens. |
| Exhort Violence | Creed | 2 | Yes |  | VOIDWATCH (WILL) | Friendly models within 8" add BRUTAL 2 to their melee attacks. |
| Living Weapons | Creed | 3 |  |  | VOIDWATCH (WILL) | Choose another friendly model within 8". It can immediately take a STRIKE action for 0 AP. This does not count toward its limit of attack actions. |
| Retribution | Creed | 2 |  |  | VOIDWATCH (WILL) | Manifest this power for 0 AP after an attack wounds this model. The attacker takes half of those wounds, to a minimum of 1. These wounds ignore ARM. The attacker cannot contest this power. Use it once in each round. |
| We Do Not Fall | Creed | 2 |  |  | VOIDWATCH (WILL) | Choose a friendly model within 8". It regains 1 lost wound, or 1d5 if the Channel roll scores 3 or more successes. It can be DOWNED. |
| Bound Forward | Directive |  |  |  | Commander | The chosen model immediately moves up to half its SPEED. It cannot be PINNED. Enemies cannot react to this move. |
| Covering Fire | Directive |  |  |  | Commander | The chosen model gains 1 OVERWATCH token. |
| Double Time | Directive |  |  |  | Commander | Until the end of the round, each friendly model now within 8" adds 2" to its SPEED. |
| Mark Target | Directive |  |  |  | Commander | Choose an enemy model in line of sight that does not have SHROUD. It becomes TARGETED. |
| On Your Feet | Directive |  |  |  | Commander | The chosen model loses all of its PINNED and STUNNED tokens. |
| Weak Points | Directive |  |  |  | Commander | Until the end of the round, the chosen model's ranged attacks add 1 to their PEN. A weapon without PEN counts as PEN 1. |
| Creeping Tendrils | Power | 4 |  |  | SWARM (WILL) | Choose a point of impact in this model's line of sight, then scatter it using the attribute this model channels with as the TN. Resolve this effect at the new point of impact with BLAST 5, STUN 1, and TEMPLATE (B). |
| Frothing Hunger | Power | 2 |  |  | SWARM (WILL) | Allied models within 8" of this model gain FRENZY. |
| Psionic Maw | Power | 3 |  | Yes | SWARM (WILL) | Make an attack against a target no more than 18" away. This attack has ANTI-KNIGHT and PINNING 1. |
| Venomous Thoughts | Power | 2 |  | Yes | SWARM (WILL) | An enemy model in this model's line of sight gains 2 BURNED tokens and a STUNNED token. |
| Voidlash | Power | 1 |  |  | Every model with CHANNEL | Choose an enemy model within 18" and in line of sight. It cannot be DOWNED. It takes 1 wound. If the Channel roll has at least 1 critical, it takes 2 wounds instead. These wounds ignore ARM. The target cannot contest this power. |
| Grasping Void | Spell | 3 |  | Yes | VOIDWATCH (MIND) | Choose an enemy model within 18" and in line of sight. It gains 1 PINNED token. |
| Inferno | Spell | 3 |  |  | VOIDWATCH (MIND) | Choose a point in line of sight and scatter it, with this model's MIND as the TN. Resolve a BLAST attack there: BLAST 2, BURN 4, TEMPLATE (B). |
| Psionic Lance | Spell | 3 |  | Yes | VOIDWATCH (MIND), SWARM (WILL) | Choose an enemy model in line of sight. It takes 1 wound for each success on the Channel roll. These wounds ignore ARM. If the target has PSIONIC, subtract its ARM. |
| Sunder Armor | Spell | 2 |  | Yes | VOIDWATCH (MIND) | Choose an enemy model within 18" and in line of sight. Until the end of the round, its ARM is 2 lower, to a minimum of 0. |
| Veil Sight | Spell | 2 |  |  | VOIDWATCH (MIND) | Each enemy model in line of sight loses SHROUD. It cannot gain SHROUD until the end of the round. Do not resolve SHADOW. |
| Void Burst | Spell | 2 |  |  | VOIDWATCH (MIND) | Each enemy model within 3" of this model takes 2 hits. Subtract ARM. |

## Weapons

| Name | Faction | Slot / kind | Traits | Rules | Classes | Armor needed |
|---|---|---|---|---|---|---|
| ANNIHILATION VENOM CANNON | Unrelenting Swarm |  | ANTI-ARMOR, ANTI-INFANTRY, BLAST 4, BURN 2, SCATTER TWICE 6, TEMPLATE (B) |  | Any | Any |
| ASSASSIN TALONS | Unrelenting Swarm |  | PEN 2 |  | Any | Any |
| CLAWS | Unrelenting Swarm |  |  |  | Any | Any |
| CLEAVER | Unrelenting Swarm |  | BRUTAL 3 |  | Any | Any |
| FANGS | Unrelenting Swarm |  | ANTI-INFANTRY |  | Any | Any |
| GRUNT TALONS | Unrelenting Swarm |  | PEN 1 |  | Any | Any |
| HEAVY HYBRID TALONS | Unrelenting Swarm |  | ANTI-INFANTRY, PEN 3 |  | Any | Any |
| HEAVY VENOM SPITTER | Unrelenting Swarm |  | BURN 1, PEN 2 |  | Any | Any |
| HORRIFIC MAW | Unrelenting Swarm |  | ANTI-INFANTRY, PEN 3, RANGE 12" |  | Any | Any |
| HULKING TALONS | Unrelenting Swarm |  | ANTI-INFANTRY, STUN 1 |  | Any | Any |
| HULKING TALONS (Siege) | Unrelenting Swarm |  | BRUTAL 3, STUN 1 |  | Any | Any |
| HYBRID TALONS | Unrelenting Swarm |  | BRUTAL 1, PEN 2 |  | Any | Any |
| LETHAL TALONS | Unrelenting Swarm |  | ANTI-INFANTRY, PEN 2 |  | Any | Any |
| PARASITIC INJECTOR | Unrelenting Swarm |  | BURN 4 |  | Any | Any |
| RAPID VENOM SPITTER | Unrelenting Swarm |  | ANTI-INFANTRY, BURN 1, SWEEP 3" |  | Any | Any |
| SALVO SPITTER | Unrelenting Swarm |  | BLAST 5, BRUTAL 2, SCATTER 6 |  | Any | Any |
| SPIKE DRIVER | Unrelenting Swarm |  | PEN 2 |  | Any | Any |
| TALONS | Unrelenting Swarm |  | PEN 1 |  | Any | Any |
| VENOM MINES | Unrelenting Swarm |  | INDIRECT, MUNITIONS (VENOM MINE), RANGE 24" |  | Any | Any |
| VENOM MORTAR | Unrelenting Swarm |  | BURN 1, INDIRECT, RANGE 18" |  | Any | Any |
| VENOM SPITTER | Unrelenting Swarm |  | BURN 1 |  | Any | Any |
| VENOM TENTACLES | Unrelenting Swarm |  | BURN 2 |  | Any | Any |
| WARRIOR TALONS | Unrelenting Swarm |  | BRUTAL 1, PEN 1 |  | Any | Any |
| Adamant Shield | Voidwatch | PRIMARY | SHIELD |  | Guardian, Commander | Breacher, Tactical |
| Combat Blade | Voidwatch | MELEE | ACCURATE 1, PARRY |  | Gunfighter, Close Assault, Scout, Sharpshooter | Recon, Tactical |
| Energy Axe | Voidwatch | MELEE | CLEAVE 2", PEN 3 |  | Gunfighter, Close Assault, Scout, Guardian | Breacher, Recon, Tactical |
| Energy Sword | Voidwatch | MELEE | PARRY, PEN 3 |  | Gunfighter, Close Assault, Scout, Guardian | Any |
| Execution Pistol | Voidwatch | SECONDARY | ANTI-SWARM, BRUTAL 2, PEN 2, RANGE 12" |  | Medic | Reinforced, Tactical |
| Fists | Voidwatch | MELEE | STUN 1 |  | Heavy Gunner | Reinforced |
| Flamethrower | Voidwatch | PRIMARY | ANTI-SWARM, BLAST 3, BURN 2, COMBO, TEMPLATE (S) |  | Gunfighter, Scout, Engineer, Commander | Tactical |
| Flamethrower Pistol | Voidwatch | SECONDARY | ANTI-BEAST, ANTI-INFANTRY, BLAST 2, BURN 2, TEMPLATE (S) |  | Any | Recon, Reinforced, Tactical |
| Fusion Cannon | Voidwatch | PRIMARY | ANTI-ARMOR, ANTI-MONSTER, BLAST 4, COMBO, PEN 5, TEMPLATE (S) |  | Gunfighter, Scout, Engineer, Commander | Recon, Tactical |
| Fusion Pistol | Voidwatch | SECONDARY | ANTI-ARMOR, ANTI-MONSTER, BLAST 3, PEN 3, TEMPLATE (S) |  | Any | Recon, Reinforced, Tactical |
| Grenade Launcher | Voidwatch | PRIMARY | COMBO, INDIRECT, MUNITIONS (GRENADE), RANGE 24" |  | Gunfighter | Reinforced, Tactical |
| HAMR A.R. | Voidwatch | PRIMARY | BRUTAL 1, SWEEP 3" |  | Gunfighter, Engineer, Commander | Tactical |
| HAMR Carbine | Voidwatch | PRIMARY | BRUTAL 1, SWEEP 2" |  | Scout, Sharpshooter, Medic, Commander | Recon, Tactical (Medic: Recon only) |
| HAMR D.M.R. | Voidwatch | PRIMARY | BRUTAL 1, HEADSHOT |  | Gunfighter, Sharpshooter, Commander | Tactical |
| HAMR H.M.G. | Voidwatch | PRIMARY | ANTI-INFANTRY, BRUTAL 1, COMBO, SWEEP 3" |  | Heavy Gunner | Breacher, Reinforced |
| HAMR Heavy Pistol | Voidwatch | SECONDARY | BRUTAL 1, PEN 1, RANGE 12" |  | Close Assault, Guardian, Medic, Zealot | Recon, Tactical |
| HAMR Pistol | Voidwatch | SECONDARY | ACCURATE 1, BRUTAL 1, RANGE 12" |  | Any | Recon, Reinforced, Tactical |
| HAMR Precision Rifle | Voidwatch | PRIMARY | ACCURATE 1, ANTI-BEAST, ANTI-INFANTRY, BRUTAL 1, HEADSHOT, HEAVY |  | Sharpshooter | Recon |
| HAMR Rifle | Voidwatch | PRIMARY | ACCURATE 1, BRUTAL 1, COMBO |  | Gunfighter, Commander | Tactical |
| HAMR Scoped Carbine | Voidwatch | PRIMARY | ACCURATE 1, BRUTAL 1 |  | Scout, Sharpshooter, Medic, Commander | Recon |
| HAMR Spitfire | Voidwatch | PRIMARY | ANTI-INFANTRY, BRUTAL 1 |  | Gunfighter, Warlock, Medic, Zealot, Commander | Breacher |
| Heavy Combat Blade | Voidwatch | MELEE | BRUTAL 1, PARRY |  | Close Assault, Scout, Sharpshooter, Medic | Recon |
| Heavy Flamethrower | Voidwatch | PRIMARY | ANTI-SWARM, BLAST 3, BURN 2, COMBO, TEMPLATE (L) |  | Heavy Gunner | Breacher, Reinforced |
| Heavy Fusion Cannon | Voidwatch | PRIMARY | ANTI-ARMOR, ANTI-MONSTER, BLAST 4, PEN 5, TEMPLATE (L) |  | Heavy Gunner | Breacher, Reinforced |
| Heavy HAMR Rifle | Voidwatch | PRIMARY | BRUTAL 1, PEN 1 |  | Gunfighter, Engineer, Commander | Reinforced, Tactical |
| Judgment Mace | Voidwatch | MELEE | ANTI-SWARM, BRUTAL 3, STUN 1 |  | Zealot | Breacher, Tactical |
| Laser Executor | Voidwatch | PRIMARY | ACCURATE 1, ANTI-ARMOR, ANTI-MONSTER, HEADSHOT, HEAVY, PEN 3 |  | Sharpshooter | Recon |
| Laser Pistol | Voidwatch | SECONDARY | ACCURATE 1, PEN 1 |  | Any | Recon, Reinforced, Tactical |
| Medical Drill | Voidwatch | MELEE | ANTI-ALL, PEN 3 |  | Medic | Any |
| Meteor Gauntlet | Voidwatch | MELEE | ANTI-BEAST, ANTI-MONSTER, PEN 2, STUN 1 |  | Gunfighter, Close Assault, Guardian, Heavy Gunner, Medic, Zealot, Commander | Breacher, Tactical |
| Meteor Hammer | Voidwatch | MELEE | ANTI-ARMOR, ANTI-MONSTER, BRUTAL 3, PEN 3 |  | Gunfighter, Close Assault, Guardian, Zealot, Commander | Breacher, Tactical |
| Meteor Mace | Voidwatch | MELEE | ANTI-ARMOR, ANTI-BEAST, PEN 2, STUN 1 |  | Guardian, Zealot, Commander | Breacher, Tactical |
| Meteor Maul | Voidwatch | MELEE | ANTI-ARMOR, ANTI-MONSTER, BRUTAL 3, CLEAVE 3", CUMBERSOME, PEN 3 |  | Close Assault, Guardian, Zealot, Commander | Tactical |
| Missile Launcher | Voidwatch | PRIMARY | GUIDED, HEAVY, MUNITIONS (MISSILE) |  | Scout, Heavy Gunner | Recon, Tactical |
| Mounted Launchers | Voidwatch | SECONDARY | INDIRECT, MUNITIONS (GRENADE), RANGE 18" |  | Close Assault | Reinforced |
| Mounted Missiles | Voidwatch | SECONDARY | GUIDED, MUNITIONS (MISSILE), RANGE 24" |  | Gunfighter | Breacher |
| Plasma Claw | Voidwatch | MELEE | ANTI-INFANTRY, CUMBERSOME, PEN 3 |  | Close Assault, Commander | Breacher, Tactical |
| Plasma Launcher | Voidwatch | PRIMARY | ANTI-BEAST, ANTI-MONSTER, HEAVY, PEN 2, VOLATILE |  | Heavy Gunner | Breacher, Reinforced |
| Plasma Pistol | Voidwatch | SECONDARY | PEN 2, RANGE 12", VOLATILE |  | Any | Recon, Reinforced, Tactical |
| Plasma Rifle | Voidwatch | PRIMARY | COMBO, PEN 2, VOLATILE |  | Gunfighter, Engineer, Commander | Tactical |
| Psionic Axe | Voidwatch | MELEE | ANTI-SWARM, CLEAVE 2", IMBUED |  | Warlock | Any |
| Psionic Sword | Voidwatch | MELEE | ANTI-SWARM, IMBUED, PARRY |  | Warlock | Any |
| Ripper Axe | Voidwatch | MELEE | ANTI-INFANTRY, CLEAVE 2" |  | Gunfighter, Close Assault, Guardian, Zealot, Commander | Recon, Reinforced, Tactical |
| Ripper Greatsword | Voidwatch | MELEE | ANTI-INFANTRY, CLEAVE 3", CUMBERSOME, PARRY |  | Close Assault, Guardian, Zealot, Commander | Recon, Reinforced, Tactical |
| Ripper Sword | Voidwatch | MELEE | ANTI-INFANTRY, PARRY |  | Gunfighter, Close Assault, Guardian, Zealot, Commander | Recon, Reinforced, Tactical |
| Rotary Cannon | Voidwatch | PRIMARY | ANTI-BEAST, ANTI-INFANTRY, SWEEP 4" |  | Heavy Gunner | Breacher |
| Suppression Cannon | Voidwatch | PRIMARY | ACCURATE 1, PEN 1, PINNING 1, SWEEP 4" |  | Heavy Gunner | Reinforced |
| Twin Flame Blitzers | Voidwatch | PRIMARY | ANTI-SWARM, BLAST 3, BURN 2, TEMPLATE (L) |  | Close Assault | Reinforced |
| Twin HAMR Blitzers | Voidwatch | PRIMARY | ANTI-INFANTRY, BRUTAL 1, RANGE 18", SWEEP 3" |  | Close Assault, Heavy Gunner | Reinforced |
| Twin Meteor Gauntlets | Voidwatch | MELEE | ANTI-ALL, BRUTAL 2, PEN 2, STUN 1 |  | Close Assault | Reinforced |
| Twin Plasma Blitzers | Voidwatch | PRIMARY | PEN 2, RANGE 18", SWEEP 3", VOLATILE |  | Heavy Gunner | Reinforced |
| Twin Plasma Claws | Voidwatch | MELEE | ANTI-BEAST, ANTI-INFANTRY, BRUTAL 1, CUMBERSOME, PARRY, PEN 3 |  | Close Assault | Breacher, Tactical |

## Munitions

| Name | Faction | Slot / kind | Traits | Rules | Classes | Armor needed |
|---|---|---|---|---|---|---|
| Acid Burster | Unrelenting Swarm | MINE, VENOM MINE | BLAST 3, BURN 2, SCATTER 6, TEMPLATE (S) |  | Any | Any |
| Bore Mine | Unrelenting Swarm | MINE, VENOM MINE | BLAST 5, BURN 2, PEN 3, SCATTER 6, TEMPLATE (S) |  | Any | Any |
| Spore Cloud | Unrelenting Swarm | MINE, VENOM MINE | BLAST 1, BURN 2, SCATTER 6, SMOKE 7, STUN 1, TEMPLATE (S) |  | Any | Any |
| AT Missile | Voidwatch | MISSILE | ANTI-ARMOR, BRUTAL 4, PEN 3 |  | Any | Any |
| Accurate Rounds | Voidwatch | CUSTOM AMMO | ACCURATE 2 |  | Any | Any |
| Airburst Missile | Voidwatch | MISSILE | ANTI-INFANTRY, BLAST 5, SCATTER 6, TEMPLATE (B) |  | Any | Any |
| Incendiary Rounds | Voidwatch | CUSTOM AMMO | BURN 2 |  | Any | Any |
| Penetrator Rounds | Voidwatch | CUSTOM AMMO | PEN 1 |  | Any | Any |
| Plasma Missile | Voidwatch | MISSILE | BLAST 5, PEN 2, SCATTER 4, TEMPLATE (B) |  | Any | Any |
| Pyro Missile | Voidwatch | MISSILE | BLAST 3, BURN 3, SCATTER 6, TEMPLATE (B) |  | Any | Any |

## Equipments

| Name | Faction | Slot / kind | Traits | Rules | Classes | Armor needed |
|---|---|---|---|---|---|---|
| AT Grenades | Voidwatch | GRENADE | BRUTAL 3, LOBBED, PEN 5 |  | Any | Recon, Reinforced, Tactical |
| AT Mines | Voidwatch | MINE | BLAST 5, DEPLOYABLE, PEN 5, TEMPLATE (S) |  | Gunfighter, Scout, Guardian, Sharpshooter, Heavy Gunner, Engineer, Zealot, Commander | Recon, Reinforced, Tactical |
| Advanced Optics | Voidwatch |  | ACCURATE 1 |  | Gunfighter, Scout, Sharpshooter, Heavy Gunner, Engineer, Warlock, Medic, Zealot, Commander | Recon, Reinforced, Tactical |
| Auto-Stim Harness | Voidwatch |  | REGENERATE |  | Any | Breacher, Reinforced, Tactical |
| Camoweave Greatcloak | Voidwatch |  | VANISH |  | Scout, Sharpshooter | Recon |
| Comms Amplifier | Voidwatch |  | AURA (ACCURATE 1) |  | Gunfighter, Scout, Sharpshooter, Engineer, Medic | Any |
| Cybernetic Limb | Voidwatch |  | BODY +1 |  | Any | Any |
| Frag Grenades | Voidwatch | GRENADE | BLAST 3, LOBBED, SCATTER 6, TEMPLATE (B) |  | Any | Recon, Reinforced, Tactical |
| Frag Mines | Voidwatch | MINE | BLAST 3, DEPLOYABLE, TEMPLATE (S) |  | Gunfighter, Scout, Guardian, Sharpshooter, Heavy Gunner, Engineer, Zealot, Commander | Recon, Reinforced, Tactical |
| Grappling Hook | Voidwatch |  | WALLCRAWLER |  | Close Assault, Scout, Sharpshooter | Recon |
| Guidon | Voidwatch |  | INSPIRING 18" |  | Guardian | Breacher, Tactical |
| Hackingkit | Voidwatch |  | MIND +1 |  | Scout, Engineer | Recon, Reinforced, Tactical |
| Jump Jets | Voidwatch |  | FLYER, SKYSTRIKE, VANISH |  | Close Assault, Warlock, Zealot, Commander | Tactical |
| Mechanical Arm Harness | Voidwatch |  | ABLATIVE 1, BRUTAL 1 |  | Engineer | Breacher, Reinforced, Tactical |
| Medical Gauntlet | Voidwatch |  | HEALING (ORGANIC) |  | Medic | Any |
| Morbid Assistant Drone | Voidwatch |  | MIND +1 |  | Gunfighter, Scout, Heavy Gunner, Engineer, Medic, Commander | Any |
| Predator Goggles | Voidwatch |  | TRUESIGHT |  | Scout, Sharpshooter | Recon |
| Psionic Dampener Cowl | Voidwatch |  | DAMPENER |  | Warlock | Breacher, Reinforced, Tactical |
| Reinforced Jump Jets | Voidwatch |  | FLYER, SKYSTRIKE |  | Heavy Gunner | Reinforced |
| Repairkit | Voidwatch |  | HEALING (INORGANIC) |  | Engineer | Recon, Reinforced, Tactical |
| Sensor Sweeper | Voidwatch |  | DETECT 12" |  | Gunfighter, Scout, Sharpshooter, Engineer, Commander | Any |
| Shielding Halo | Voidwatch |  | ABLATIVE 2 |  | Guardian, Heavy Gunner, Zealot, Commander | Breacher, Reinforced, Tactical |
| Shock Grenades | Voidwatch | GRENADE | BLAST 1, BURN 1, LOBBED, SCATTER 6, STUN 1, TEMPLATE (B) |  | Gunfighter, Close Assault, Scout, Guardian, Sharpshooter, Heavy Gunner, Engineer, Zealot, Commander | Recon, Reinforced, Tactical |
| Shock Mines | Voidwatch | MINE | BLAST 1, BURN 1, DEPLOYABLE, STUN 1, TEMPLATE (S) |  | Gunfighter, Scout, Guardian, Sharpshooter, Heavy Gunner, Engineer, Zealot, Commander | Recon, Reinforced, Tactical |
| Smoke Grenades | Voidwatch | GRENADE | LOBBED, SCATTER 6, SMOKE 7, TEMPLATE (B) |  | Scout, Sharpshooter, Warlock, Medic | Recon |
| Toolkit | Voidwatch |  | MIND +1 |  | Gunfighter, Close Assault, Scout, Guardian, Sharpshooter, Heavy Gunner, Engineer, Commander | Recon, Reinforced, Tactical |

## Abilitys

| Name | Faction | Slot / kind | Traits | Rules | Classes | Armor needed |
|---|---|---|---|---|---|---|
| Order of the Centurion | Voidwatch | ORDER |  | Once per round, this model gains ADVANTAGE 1 on a roll of its choice. | Any | Any |
| Order of the Chalice | Voidwatch | ORDER | BRUTAL 1 | This model rolls 5 dice in melee instead of 4 (stacking with ANTI-X), and all of its melee weapons gain BRUTAL +1. | Any | Any |
| Order of the Forgeborn | Voidwatch | ORDER | IMMUNITY (BURNED) | This model's melee weapons gain BURN 3. | Any | Any |
| Order of the Iron Path | Voidwatch | ORDER |  | The first time this model would drop to 0 wounds, it only drops to 1 instead. | Any | Any |
| Order of the Predators | Voidwatch | ORDER | TRUESIGHT | This model gains TRUESIGHT out to 18". | Any | Any |
| Order of the Stalwart | Voidwatch | ORDER |  | This model gains +2ARM from cover instead of +1. When attacking from cover, gain ADVANTAGE 1 on the attack. | Any | Any |
| Order of the Stormfront | Voidwatch | ORDER |  | This model uses its full SPEED when it repositions and adds 2" to all DODGE distances. | Any | Any |
| Order of the Vigilant | Voidwatch | ORDER |  | This model gains 3 tokens when it takes the OVERWATCH action, instead of 2. | Any | Any |
| Order of the Watchful | Voidwatch | ORDER | MUNITIONS (CUSTOM AMMO) | This model may use CUSTOM AMMO in any HAMR weapon. | Any | Any |
| Order of the Whisper | Voidwatch | ORDER | SILENT, STEALTH | This model has STEALTH and all of its weapons are SILENT. | Any | Any |
| Supersoldier | Voidwatch | BASELINE |  | This model may make up to 2 attack actions in the same activation. | Any | Any |

## Enemy units: Unrelenting Swarm

| Unit | Threat Cost | Profile | Keywords | Traits | Primary weapon | Secondary weapon | Notes |
|---|---|---|---|---|---|---|---|
| SIEGE CANNON | 13 | SPD 4" \| BOD 6 \| MND 2 \| WIL 2 \| SIG 9 \| ARM 2 \| WND 12 \| AP 3 | ARMOR, ARTILLERY, MONSTER, SWARM, TITAN | UPRIGHT | ANNIHILATION VENOM CANNON \| ANTI-ARMOR, ANTI-INFANTRY, BLAST 4, BURN 2, SCATTER TWICE 6, TEMPLATE (B) | HULKING TALONS (Siege) \| BRUTAL 3, STUN 1 |  |
| SIEGE WARLOCK | 13 | SPD 5" \| BOD 6 \| MND 6 \| WIL 8 \| SIG 8 \| ARM 3 \| WND 15 \| AP 3 | ARMOR, MONSTER, PSIONIC, SWARM, TITAN | CHANNEL (WILL), SHIELD, UPRIGHT | HULKING TALONS (Siege) \| BRUTAL 3, STUN 1 |  |  |
| TYRANT ASSASSIN | 13 | SPD 7" \| BOD 8 \| MND 7 \| WIL 6 \| SIG 6 \| ARM 2 \| WND 15 \| AP 3 | MONSTER, PSIONIC, SWARM, TITAN | CHANNEL (WILL), DEADLY, STEALTH | HULKING TALONS \| ANTI-INFANTRY, STUN 1 | ASSASSIN TALONS \| PEN 2 |  |
| TYRANT COMMANDER | 13 | SPD 6" \| BOD 8 \| MND 6 \| WIL 8 \| SIG 8 \| ARM 3 \| WND 18 \| AP 3 | ARMOR, COMMAND, MONSTER, PSIONIC, SWARM, TITAN | CHANNEL (WILL), DEADLY, REGENERATE, UPRIGHT | HULKING TALONS \| ANTI-INFANTRY, STUN 1 | CLEAVER \| BRUTAL 3 |  |
| TYRANT FLOATER | 13 | SPD 5" \| BOD 6 \| MND 8 \| WIL 9 \| SIG 6 \| ARM 1 \| WND 12 \| AP 3 | BEAST, FLOATER, PSIONIC, SWARM, TITAN | CHANNEL (WILL), FLYER | WARRIOR TALONS \| BRUTAL 1, PEN 1 |  |  |
| TYRANT MESSENGER | 13 | SPD 6" \| BOD 6 \| MND 7 \| WIL 8 \| SIG 7 \| ARM 2 \| WND 15 \| AP 3 | MONSTER, PSIONIC, SWARM, TITAN | CHANNEL (WILL) | ASSASSIN TALONS \| PEN 2 |  |  |
| ARMORED DEVOURER | 8 | SPD 5" \| BOD 8 \| MND 3 \| WIL 5 \| SIG 8 \| ARM 3 \| WND 15 \| AP 3 | ARMOR, DEVOURER, MONSTER, SWARM | CONSUME, SHIELD | HORRIFIC MAW \| ANTI-INFANTRY, PEN 3, RANGE 12" | HULKING TALONS \| ANTI-INFANTRY, STUN 1 |  |
| ARMORED DIGGER | 8 | SPD 7" \| BOD 7 \| MND 3 \| WIL 5 \| SIG 7 \| ARM 3 \| WND 15 \| AP 3 | ARMOR, BEAST, DIGGER, SWARM | BURROW | HULKING TALONS \| ANTI-INFANTRY, STUN 1 |  |  |
| BRUTE SLASHER | 8 | SPD 6" \| BOD 8 \| MND 3 \| WIL 4 \| SIG 8 \| ARM 3 \| WND 12 \| AP 3 | ARMOR, MONSTER, SWARM | DEADLY, SHIELD | HULKING TALONS \| ANTI-INFANTRY, STUN 1 | WARRIOR TALONS \| BRUTAL 1, PEN 1 |  |
| BRUTE VOLLEYER | 8 | SPD 6" \| BOD 8 \| MND 3 \| WIL 4 \| SIG 8 \| ARM 3 \| WND 12 \| AP 3 | ARMOR, ARTILLERY, MONSTER, SWARM | SHIELD | SALVO SPITTER \| BLAST 5, BRUTAL 2, SCATTER 6 | WARRIOR TALONS \| BRUTAL 1, PEN 1 |  |
| FLOATER SORCERER | 8 | SPD 6" \| BOD 3 \| MND 6 \| WIL 9 \| SIG 5 \| ARM 0 \| WND 7 \| AP 3 | APEX, BEAST, FLOATER, PSIONIC, SWARM | CHANNEL (WILL), FLYER | WARRIOR TALONS \| BRUTAL 1, PEN 1 |  |  |
| HYBRID COMMANDER | 8 | SPD 8" \| BOD 7 \| MND 7 \| WIL 7 \| SIG 4 \| ARM 1 \| WND 12 \| AP 3 | COMMAND, HYBRID, INFANTRY, PSIONIC, SWARM | CHANNEL (WILL), STEALTH, WALLCRAWLER | HEAVY HYBRID TALONS \| ANTI-INFANTRY, PEN 3 |  |  |
| LEAPER NIGHTMARE | 8 | SPD 8" \| BOD 8 \| MND 8 \| WIL 8 \| SIG 2 \| ARM 1 \| WND 12 \| AP 3 | INFANTRY, LEAPER, SWARM | AMBUSH, SHADOW, STEALTH | LETHAL TALONS \| ANTI-INFANTRY, PEN 2 |  |  |
| MORTAR WARLOCK | 8 | SPD 6" \| BOD 6 \| MND 7 \| WIL 8 \| SIG 7 \| ARM 2 \| WND 12 \| AP 3 | ARTILLERY, MONSTER, PSIONIC, SWARM | CHANNEL (WILL), UPRIGHT | WARRIOR TALONS \| BRUTAL 1, PEN 1 |  |  |
| COMMAND WARRIOR FLYER | 5 | SPD 10" \| BOD 7 \| MND 6 \| WIL 5 \| SIG 6 \| ARM 2 \| WND 7 \| AP 3 | COMMAND, INFANTRY, SWARM, WARRIOR | FLYER, FRENZY | WARRIOR TALONS \| BRUTAL 1, PEN 1 |  |  |
| COMMAND WARRIOR SLASHER | 5 | SPD 7" \| BOD 7 \| MND 6 \| WIL 5 \| SIG 6 \| ARM 2 \| WND 7 \| AP 3 | COMMAND, INFANTRY, SWARM, WARRIOR | DEADLY, FRENZY | WARRIOR TALONS \| BRUTAL 1, PEN 1 | WARRIOR TALONS \| BRUTAL 1, PEN 1 |  |
| FLOATER POISONER | 5 | SPD 6" \| BOD 2 \| MND 5 \| WIL 7 \| SIG 4 \| ARM 0 \| WND 7 \| AP 3 | BEAST, FLOATER, SWARM | FLYER | VENOM TENTACLES \| BURN 2 |  |  |
| LEAPER ASSASSIN | 5 | SPD 8" \| BOD 7 \| MND 7 \| WIL 6 \| SIG 3 \| ARM 2 \| WND 7 \| AP 3 | INFANTRY, LEAPER, SWARM | AMBUSH, SHADOW, STEALTH | LETHAL TALONS \| ANTI-INFANTRY, PEN 2 |  |  |
| LEAPER WARLOCK | 5 | SPD 8" \| BOD 6 \| MND 7 \| WIL 7 \| SIG 3 \| ARM 2 \| WND 7 \| AP 3 | INFANTRY, LEAPER, PSIONIC, SWARM | CHANNEL (WILL), SHADOW, STEALTH | ASSASSIN TALONS \| PEN 2 |  |  |
| MORTAR MINELAYER | 5 | SPD 5" \| BOD 7 \| MND 3 \| WIL 4 \| SIG 7 \| ARM 2 \| WND 7 \| AP 3 | ARTILLERY, MINELAYER, MONSTER, SWARM | UPRIGHT | VENOM MINES \| INDIRECT, MUNITIONS (VENOM MINE), RANGE 24" |  |  |
| PARASITE FLYER | 5 | SPD 10" \| BOD 4 \| MND 5 \| WIL 6 \| SIG 4 \| ARM 1 \| WND 7 \| AP 3 | BEAST, SWARM | FLYER | PARASITIC INJECTOR \| BURN 4 |  |  |
| DIGGER SLASHER | 3 | SPD 7" \| BOD 5 \| MND 4 \| WIL 4 \| SIG 4 \| ARM 1 \| WND 3 \| AP 2 | BEAST, DIGGER, SWARM | AMBUSH, BURROW, STEALTH | WARRIOR TALONS \| BRUTAL 1, PEN 1 |  |  |
| FLOATER WARLOCK | 3 | SPD 6" \| BOD 2 \| MND 5 \| WIL 7 \| SIG 4 \| ARM 0 \| WND 3 \| AP 2 | BEAST, FLOATER, PSIONIC, SWARM | CHANNEL (WILL), FLYER | WARRIOR TALONS \| BRUTAL 1, PEN 1 |  |  |
| GUARDIAN SLASHER | 3 | SPD 5" \| BOD 6 \| MND 5 \| WIL 5 \| SIG 7 \| ARM 3 \| WND 5 \| AP 2 | ARMOR, BEAST, GUARDIAN, SWARM |  | CLEAVER \| BRUTAL 3 |  |  |
| GUARDIAN SNIPER | 3 | SPD 5" \| BOD 6 \| MND 5 \| WIL 5 \| SIG 7 \| ARM 3 \| WND 5 \| AP 2 | ARMOR, BEAST, GUARDIAN, SWARM | WATCHER | SPIKE DRIVER \| PEN 2 | WARRIOR TALONS \| BRUTAL 1, PEN 1 |  |
| GUARDIAN SPITTER | 3 | SPD 5" \| BOD 6 \| MND 5 \| WIL 5 \| SIG 7 \| ARM 3 \| WND 5 \| AP 2 | ARMOR, BEAST, GUARDIAN, SWARM | WATCHER | RAPID VENOM SPITTER \| ANTI-INFANTRY, BURN 1, SWEEP 3" | WARRIOR TALONS \| BRUTAL 1, PEN 1 |  |
| LEAPER SLASHER | 3 | SPD 8" \| BOD 5 \| MND 5 \| WIL 5 \| SIG 6 \| ARM 1 \| WND 3 \| AP 2 | INFANTRY, LEAPER, SWARM | STEALTH | ASSASSIN TALONS \| PEN 2 |  |  |
| HYBRID SLASHER | 2 | SPD 8" \| BOD 5 \| MND 4 \| WIL 4 \| SIG 4 \| ARM 1 \| WND 2 \| AP 2 | HORDE, HYBRID, INFANTRY, SWARM | DEADLY, SHADOW, STEALTH, WALLCRAWLER | HYBRID TALONS \| BRUTAL 1, PEN 2 | CLAWS |  |
| WARRIOR GUNNER | 2 | SPD 6" \| BOD 6 \| MND 4 \| WIL 5 \| SIG 6 \| ARM 2 \| WND 4 \| AP 2 | INFANTRY, SWARM, WARRIOR | FRENZY | RAPID VENOM SPITTER \| ANTI-INFANTRY, BURN 1, SWEEP 3" | TALONS \| PEN 1 |  |
| WARRIOR SLASHER | 2 | SPD 6" \| BOD 6 \| MND 4 \| WIL 5 \| SIG 6 \| ARM 2 \| WND 4 \| AP 2 | INFANTRY, SWARM, WARRIOR | FRENZY | WARRIOR TALONS \| BRUTAL 1, PEN 1 |  |  |
| WARRIOR SPITTER | 2 | SPD 6" \| BOD 6 \| MND 4 \| WIL 5 \| SIG 6 \| ARM 2 \| WND 4 \| AP 2 | INFANTRY, SWARM, WARRIOR | FRENZY | HEAVY VENOM SPITTER \| BURN 1, PEN 2 | TALONS \| PEN 1 |  |
| GRUNT MORTAR | 1 | SPD 7" \| BOD 4 \| MND 2 \| WIL 4 \| SIG 5 \| ARM 0 \| WND 2 \| AP 2 | ARTILLERY, GRUNT, INFANTRY, SWARM |  | VENOM MORTAR \| BURN 1, INDIRECT, RANGE 18" | CLAWS |  |
| GRUNT SLASHER | 1 | SPD 7" \| BOD 4 \| MND 2 \| WIL 4 \| SIG 5 \| ARM 0 \| WND 2 \| AP 2 | GRUNT, HORDE, INFANTRY, SWARM | WALLCRAWLER | GRUNT TALONS \| PEN 1 |  |  |
| GRUNT SPITTER | 1 | SPD 7" \| BOD 4 \| MND 2 \| WIL 4 \| SIG 5 \| ARM 0 \| WND 2 \| AP 2 | GRUNT, HORDE, INFANTRY, SWARM | WALLCRAWLER | VENOM SPITTER \| BURN 1 | CLAWS |  |
| SPAWN SWARM | 1 | SPD 8" \| BOD 3 \| MND 3 \| WIL 3 \| SIG 4 \| ARM 0 \| WND 5 \| AP 2 | HORDE, INFANTRY, SWARM | WALLCRAWLER | FANGS \| ANTI-INFANTRY |  |  |

## Spawn group sizes (by Threat Cost)

| Threat Cost | Group size |
|---|---|
| 1–1 | 2–5 |
| 2–2 | 2–3 |
| 3–None | 1–1 |
