# Teleport Gazetteer

Every destination accepted by `.tele <name>` on this realm — **269** of them across **31** maps, read from `classicmangos.game_tele`.

`.tele` needs GM level 1 (moderator). Names are matched case-insensitively, so `.tele gadgetzan` works; if nothing matches exactly, the first destination whose name *contains* what you typed is used.

## How the location column was derived

`game_tele` stores only a name, a map and coordinates — there is no description field. The **Location** column is therefore inferred, not authoritative:

- **90** are anchored to the nearest innkeeper or flight master within 500 yards. These are reliable — those NPCs sit in named settlements.
- **172** fall back to the nearest ordinary NPC within 250 yards. Treat these as a hint about the neighbourhood, not a precise address.
- **7** are open wilderness with nothing close enough to name.

Spawns that pick their creature at random (`creature_spawn_entry`) were used only when every candidate shares one name: 167 were, 3085 were skipped as ambiguous, and 718 have no entry to resolve.

Coordinates are the ground truth in every case.

## Destinations to avoid

**Testing** — developer test map with no terrain in this client — nothing was extracted for it, so there is nothing to stand on.

> `ScottTest`

## Destinations

### Eastern Kingdoms (126)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `AeriePeak` | Innkeeper Thulfram <Innkeeper> | 260.4 | -2125.2 | 119.6 |
| `AlgazStation` | near Gothor Brumn | -4817.0 | -2656.3 | 327.1 |
| `AlteracMountains` | near Crushridge Ogre | 370.8 | -491.4 | 175.4 |
| `Ambermill` | near Dalaran Warder | -129.1 | 835.6 | 63.6 |
| `AngorFortress` | near Shadowforge Warrior | -6398.5 | -3166.7 | 299.8 |
| `ArathiHighlands` | Cedrik Prose <Gryphon Master> | -1508.5 | -2732.1 | 32.5 |
| `Badlands` | near 7:XT | -6779.2 | -3423.6 | 241.7 |
| `Beggar'sHaunt` | Felicia Maline <Gryphon Master> | -10361.1 | -1529.9 | 91.5 |
| `BlackrockDepths` | near Fire Beetle | -7179.3 | -921.2 | 165.8 |
| `BlackrockMountain` | near Blackrock Drake | -7494.9 | -1123.5 | 265.5 |
| `BlackrockSpire` | near Bodley | -7527.1 | -1226.8 | 285.7 |
| `BlackrockStronghold` | near Blackrock Battlemaster | -7733.4 | -1510.2 | 132.8 |
| `BlastedLands` | Alexandra Constantine <Gryphon Master> | -11182.5 | -3016.7 | 7.4 |
| `BootyBay` | Gringer <Wind Rider Master> | -14297.2 | 531.0 | 8.8 |
| `BrewnallVillage` | near Rejold Barleybrew | -5385.0 | 310.3 | 394.2 |
| `Brill` | Zachariah Post <Undead Horse Merchant> | 2259.2 | 290.4 | 34.1 |
| `BurningSteppes` | near Fire Beetle | -8118.5 | -1633.8 | 133.0 |
| `CaerDarrow` | near Eva Sarkhoff | 1248.8 | -2604.1 | 91.0 |
| `Chillwind Camp` | Bibilfaz Featherwhistle <Gryphon Master> | 952.3 | -1426.7 | 64.6 |
| `ColdridgeValley` | near Coldridge Mountaineer | -6231.8 | 333.0 | 383.2 |
| `Corin'sCrossing` | near Gibbering Ghoul | 2012.3 | -4470.7 | 73.6 |
| `Crypt` | near Skeletal Mage | -11052.9 | -1568.9 | 27.2 |
| `Dalaran` | near Elemental Slave | 335.5 | 204.8 | 42.1 |
| `Darkshire` | Innkeeper Trelayne <Innkeeper> | -10573.0 | -1182.5 | 28.0 |
| `DeadwindPass` | near Sky Shadow | -10438.8 | -1932.8 | 104.6 |
| `Deathknell` | near Executor Arren | 1843.5 | 1590.0 | 93.3 |
| `DreadmaulHold` | near Bloodmage Lynnore | -10895.0 | -2933.2 | 12.8 |
| `DreadmaulRock` | Vahgruk <Wind Rider Master> | -7734.8 | -2609.0 | 165.1 |
| `DunAlgaz` | near Black Slime | -4086.4 | -2604.4 | 44.8 |
| `DunGarok` | near Tamra Stormpike | -1257.0 | -1189.5 | 39.0 |
| `DunModr` | near Dark Iron Saboteur | -2600.5 | -2350.8 | 83.0 |
| `DunMorogh` | Milli Featherwhistle <Mechanostrider Merchant> | -5451.6 | -657.0 | 392.7 |
| `DurnholdeKeep` | near Syndicate Watchman | -483.5 | -1426.2 | 89.2 |
| `Duskwood` | near Watcher Dodds | -10898.3 | -364.8 | 39.3 |
| `EasternPlaguelands` | near Noxious Plaguebat | 2301.0 | -4613.4 | 73.6 |
| `EastwallGate` | near Monstrous Plaguebat | 3194.9 | -4039.0 | 108.0 |
| `ElwynnForest` | Innkeeper Farley <Innkeeper> | -9617.1 | -288.9 | 57.3 |
| `FenrisIsle` | near Rot Hide Brute | 998.2 | 736.5 | 59.3 |
| `FlameCrest` | Vahgruk <Wind Rider Master> | -7501.5 | -2183.1 | 165.9 |
| `Gnomeregan` | near Caverndeep Invader | -5163.5 | 925.4 | 257.2 |
| `Goldshire` | Innkeeper Farley <Innkeeper> | -9448.5 | 68.2 | 56.3 |
| `GrimBatol` | — | -4074.4 | -3459.5 | 281.4 |
| `Grom'golBaseCamp` | Thysta <Wind Rider Master> | -12388.9 | 172.6 | 2.8 |
| `GurubashiArena` | near Short John Mithril | -13226.3 | 232.0 | 33.3 |
| `Hammerfall` | Innkeeper Adegwa <Innkeeper> | -941.0 | -3526.7 | 70.9 |
| `Hearthglen` | near Scarlet Sentinel | 2793.1 | -1621.4 | 129.3 |
| `HillsbradFoothills` | Darla Harris <Gryphon Master> | -436.7 | -581.3 | 53.6 |
| `Ironforge` | Innkeeper Firebrew <Innkeeper> | -4918.9 | -940.4 | 501.6 |
| `Jintha'Alor` | near Vilebranch Warrior | -233.8 | -4121.9 | 117.6 |
| `Karazhan` | near Wailing Spectre | -11118.9 | -2010.3 | 47.1 |
| `Kargath` | Innkeeper Shul'kar <Innkeeper> | -6692.5 | -2175.3 | 244.1 |
| `Kharanos` | Innkeeper Belm <Innkeeper> | -5597.3 | -483.4 | 397.0 |
| `Lakeshire` | Innkeeper Brianna <Innkeeper> | -9266.6 | -2188.8 | 64.1 |
| `Light'sHopeChapel` | Khaelyn Steelwing <Gryphon Master> | 2279.7 | -5310.0 | 87.1 |
| `LochModan` | Innkeeper Hearthstove <Innkeeper> | -5202.9 | -2855.2 | 336.8 |
| `LothosRiftwaker` | near Lothos Riftwaker | -7512.4 | -1043.4 | 181.6 |
| `MenethilHarbor` | Shellei Brondir <Gryphon Master> | -3769.3 | -744.3 | 8.0 |
| `Moonbrook` | near Defias Profiteer | -10986.7 | 1542.8 | 44.8 |
| `Morgan'sVigil` | Borgus Stoutarm <Gryphon Master> | -8372.8 | -2754.5 | 186.6 |
| `Naxxramas` | near Hate Shrieker | 3120.2 | -3724.9 | 137.7 |
| `NethergardeKeep` | Alexandra Constantine <Gryphon Master> | -10999.8 | -3380.1 | 62.3 |
| `NorthshireValley` | near Northshire Guard | -8921.1 | -119.1 | 82.2 |
| `OrbOfCommand` | near Scarshield Sentry | -7663.7 | -1217.4 | 287.8 |
| `Plaguewood` | near Hate Shrieker | 3065.4 | -3704.0 | 120.9 |
| `PyrewoodVillage` | near Pyrewood Elder | -388.1 | 1543.7 | 18.2 |
| `Quel'DanilLodge` | near Highvale Marksman | 226.3 | -2777.6 | 123.4 |
| `RavenHill` | near Jitters | -10742.2 | 330.6 | 38.3 |
| `RavenholdtManor` | near Master Kang | -9.5 | -1569.5 | 194.6 |
| `RebelCamp` | near Private Merle | -11322.4 | -202.5 | 75.6 |
| `RedridgeMountains` | Ariena Stormfeather <Gryphon Master> | -9551.8 | -2204.7 | 93.5 |
| `RefugePointe` | Cedrik Prose <Gryphon Master> | -1246.6 | -2529.3 | 20.6 |
| `RevantuskVillage` | Lard <Innkeeper> | -557.2 | -4581.3 | 9.6 |
| `RuinsOfAlterac` | near Crushridge Mage | 629.7 | -348.1 | 151.1 |
| `RuinsOfAndorhal` | Bibilfaz Featherwhistle <Gryphon Master> | 1400.6 | -1493.9 | 54.8 |
| `ScarletMonastery` | near Scarlet Sentry | 2872.6 | -764.4 | 160.3 |
| `Scholomance` | near Elder Moonstrike | 1269.6 | -2556.2 | 93.6 |
| `SearingGorge` | Grisha <Wind Rider Master> | -7012.5 | -1065.1 | 241.8 |
| `SentinelHill` | Thor <Gryphon Master> | -10624.5 | 1096.7 | 33.8 |
| `Seradane` | near Dreamtracker | 799.7 | -3995.7 | 122.0 |
| `ShadowFangKeep` | near Pyrewood Elder | -234.7 | 1561.6 | 76.9 |
| `SilverpineForest` | Karos Razok <Bat Handler> | 878.7 | 1359.3 | 50.4 |
| `SkulkRock` | near Green Sludge | 369.9 | -3802.8 | 170.1 |
| `Southshore` | Innkeeper Anderson <Innkeeper> | -853.2 | -533.5 | 10.0 |
| `Stockade` | Innkeeper Allison <Innkeeper> | -8787.4 | 828.4 | 97.6 |
| `Stonard` | Breyk <Wind Rider Master> | -10446.9 | -3261.9 | 20.2 |
| `Stonewatch` | near Blackrock Shadowcaster | -9323.5 | -3030.8 | 132.6 |
| `StonewroughtDam` | near Mountaineer Angst | -4750.1 | -3328.0 | 310.3 |
| `Stormwind` | Innkeeper Allison <Innkeeper> | -8833.4 | 628.6 | 94.0 |
| `Strahnbrad` | near Syndicate Spy | 659.8 | -959.3 | 164.4 |
| `StranglethornVale` | near Jungle Thunderer | -12644.3 | -377.4 | 10.1 |
| `Stratholme` | near Anthion Harmon | 3352.9 | -3379.0 | 144.8 |
| `StromgardeKeep` | near Rat | -1551.2 | -1808.1 | 67.5 |
| `SwampOfSorrows` | near Molt Thorn | -10345.4 | -2773.4 | 22.0 |
| `TarrenMill` | Innkeeper Shay <Innkeeper> | -34.1 | -923.4 | 54.6 |
| `TempleOfAtal'Hakkar` | near Jade | -10450.3 | -3825.4 | 18.1 |
| `Terrordale` | near Crypt Fiend | 2957.9 | -2794.8 | 110.5 |
| `TheAltarOfZul` | near Vilebranch Soothsayer | -271.7 | -3438.5 | 187.2 |
| `TheBulwark` | near Werg Thickblade | 1712.0 | -719.8 | 54.3 |
| `TheCauldron` | Lanie Reed <Gryphon Master> | -6939.5 | -1263.2 | 179.7 |
| `TheDarkPortal` | near Elder Bellowrage | -11840.1 | -3196.6 | -29.6 |
| `TheDeadmines` | near Defias Worker | -11208.7 | 1673.5 | 24.6 |
| `TheFungalVale` | near Diseased Flayer | 2448.9 | -3708.7 | 177.9 |
| `TheGrindingQuarry` | near Quarry Slave | -7390.7 | -941.6 | 169.4 |
| `TheHarborage` | near Swamp Jaguar | -10126.0 | -2834.7 | 22.2 |
| `TheHinterlands` | near Primitive Owlbeast | 119.4 | -3190.4 | 117.3 |
| `TheLoch` | near Loch Crocolisk | -5289.8 | -3482.6 | 297.6 |
| `Thelsamar` | Innkeeper Hearthstove <Innkeeper> | -5352.5 | -2948.5 | 323.8 |
| `TheMarrisStead` | near Nathanos Blightcaller | 1869.1 | -3213.9 | 124.6 |
| `TheMoltenSpan` | near Lothos Riftwaker | -7538.5 | -1063.5 | 181.0 |
| `TheSepulcher` | Karos Razok <Bat Handler> | 504.5 | 1539.1 | 129.5 |
| `TheStockades` | Innkeeper Allison <Innkeeper> | -8787.4 | 828.4 | 97.6 |
| `TheSunkenTemple` | near Murk Spitter | -10177.9 | -3994.9 | -111.2 |
| `TheTaintedScar` | near Felguard Elite | -11892.7 | -2647.1 | -4.7 |
| `TheVice` | near Deadwind Brute | -10879.6 | -2207.0 | 122.5 |
| `ThoriumPoint` | Lanie Reed <Gryphon Master> | -6506.5 | -1150.0 | 307.7 |
| `TirisfalGlades` | Innkeeper Renee <Innkeeper> | 2036.0 | 161.3 | 33.9 |
| `TirisfalGladesZeppelin` | Zachariah Post <Undead Horse Merchant> | 2063.3 | 273.6 | 94.1 |
| `TowerOfIlgalar` | near Shadowhide Slayer | -9284.8 | -3346.9 | 109.8 |
| `TwilightGrove` | near World Trigger | -10384.3 | -421.6 | 63.6 |
| `Tyr'sHand` | near Scarlet Warder | 1684.8 | -5320.4 | 73.6 |
| `Uldaman` | near Shadowforge Surveyor | -6071.4 | -2955.2 | 209.8 |
| `Undercity` | Michael Garrett <Bat Handler> | 1584.1 | 242.0 | -52.2 |
| `WesternPlaguelands` | near Blighted Zombie | 1728.7 | -1602.2 | 63.4 |
| `Westfall` | Innkeeper Heather <Innkeeper> | -10235.2 | 1222.5 | 43.6 |
| `Wetlands` | near Einar Stonegrip | -3242.8 | -2469.0 | 15.9 |
| `Zul'Gurub` | near Gurubashi Warrior | -11916.7 | -1215.7 | 92.3 |

### Kalimdor (93)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `Ashenvale` | near Ghostpaw Alpha | 1928.3 | -2165.9 | 93.8 |
| `Astranaar` | Innkeeper Kimlya <Innkeeper> | 2676.2 | -422.9 | 107.1 |
| `Auberdine` | Innkeeper Shaussiy <Innkeeper> | 6501.4 | 481.6 | 6.3 |
| `Azshara` | Kroum <Wind Rider Master> | 3341.4 | -4603.8 | 92.5 |
| `Barrens` | Innkeeper Boorand Plainswind <Innkeeper> | 49.0 | -2715.6 | 91.7 |
| `BlackfathomDeeps` | near Blackfathom Oracle | 4250.0 | 740.1 | -25.7 |
| `BloodhoofVillage` | Harb Clawhoof <Kodo Mounts> | -2240.9 | -399.2 | -9.4 |
| `BloodvenomPost` | Brakkar <Wind Rider Master> | 5128.9 | -343.5 | 355.0 |
| `BoughShadow` | near Dreamstalker | 3291.1 | -3730.5 | 173.5 |
| `BrackenwallVillage` | Shardi <Wind Rider Master> | -3130.7 | -2908.4 | 34.1 |
| `CampAparaje` | near Squirrel | -44.6 | -505.1 | -46.1 |
| `CampMojache` | Shyn <Wind Rider Master> | -4396.7 | 224.8 | 25.4 |
| `CampNarache` | near Grull Hawkwind | -2919.3 | -264.5 | 53.6 |
| `CampTaurajo` | Omusa Thunderhorn <Wind Rider Master> | -2363.1 | -1913.8 | 95.8 |
| `CavernsOfTime` | near Tick | -8204.9 | -4495.2 | 9.0 |
| `CenarionHold` | Calandrath <Innkeeper> | -6818.1 | 733.8 | 41.6 |
| `Darkshore` | near Sentinel Tysha Moonblade | 5756.2 | 298.5 | 20.6 |
| `Darnassus` | Innkeeper Saelienne <Innkeeper> | 9949.6 | 2284.2 | 1341.4 |
| `Desolace` | near Roach | -606.4 | 2211.8 | 93.0 |
| `DireMaulEast` | near Grimtotem Shaman | -3980.8 | 789.0 | 161.0 |
| `DireMaulNorth` | near Gordok Mauler | -3521.3 | 1085.2 | 161.1 |
| `DireMaulWest` | near Gordok Mauler | -3828.0 | 1250.2 | 160.2 |
| `Dolanaar` | Innkeeper Keldamyr <Innkeeper> | 9848.4 | 967.0 | 1306.4 |
| `DreamBough` | near Jademir Tree Warder | -2880.9 | 1887.4 | 52.6 |
| `Durotar` | near Rezlak | 1007.8 | -4446.2 | 11.2 |
| `DurotarZeppelin` | Innkeeper Gryshka <Innkeeper> | 1341.0 | -4638.6 | 53.5 |
| `DustwallowMarsh` | near Mottled Drywallow Crocolisk | -4043.7 | -2991.3 | 36.4 |
| `EchoIsles` | Zjolnir <Raptor Handler> | -1041.6 | -5346.7 | 0.2 |
| `EmeraldSanctuary` | near Greta Mosshoof | 3986.7 | -1293.6 | 250.1 |
| `Everlook` | Innkeeper Vizzie <Innkeeper> | 6725.7 | -4619.4 | 720.9 |
| `FeathermoonStronghold` | Innkeeper Shyria <Innkeeper> | -4317.5 | 3287.3 | 18.3 |
| `Felwood` | near Felpaw Wolf | 4102.2 | -1006.8 | 272.7 |
| `Feralas` | near Ironfur Bear | -4841.2 | 1309.4 | 81.4 |
| `FreewindPost` | Nyse <Wind Rider Master> | -5431.8 | -2449.4 | 89.3 |
| `Gadgetzan` | Innkeeper Fizzgrimble <Innkeeper> | -7177.1 | -3785.3 | 8.4 |
| `GatesOfAhn'Qiraj` | near Colossal Anubisath Warbringer | -8216.1 | 1536.4 | 1.3 |
| `GhostWalkerPost` | near Ghost Walker Brave | -1224.5 | 1728.5 | 90.1 |
| `GMIsland` | near Spirit Healer | 16226.2 | 16257.0 | 13.2 |
| `GMPrison` | near Spirit Healer | 16226.4 | 16403.4 | -64.4 |
| `HyjalSummit` | near Blisterpaw Hyena | -8177.9 | -4181.2 | -167.6 |
| `Maraudon` | Innkeeper Sikewa <Innkeeper> | -1419.1 | 2908.1 | 137.5 |
| `MaraudonOrange` | near Ambereye Basilisk | -1464.1 | 2615.2 | 76.7 |
| `MaraudonPurple` | Innkeeper Sikewa <Innkeeper> | -1188.4 | 2879.6 | 85.8 |
| `Marshal'sRefuge` | Gryfe <Flight Master> | -6152.2 | -1087.6 | -201.4 |
| `MirageRaceway` | near Daisy | -6221.4 | -3927.6 | -58.7 |
| `Moonglade` | Faustron <Wind Rider Master> | 7654.3 | -2232.9 | 462.1 |
| `MoongladeHordeFlypoint` | Faustron <Wind Rider Master> | 7486.4 | -2124.2 | 490.7 |
| `Mor'shanBaseCamp` | near Horde Laborer | 1035.6 | -2106.0 | 122.9 |
| `Mudsprocket` | near Withervine Bark Ripper | -4573.8 | -3173.2 | 34.1 |
| `Mulgore` | Harb Clawhoof <Kodo Mounts> | -2192.6 | -736.3 | -13.3 |
| `Nighthaven` | near Squirrel | 7966.9 | -2491.0 | 487.7 |
| `Nijel'sPoint` | Baritanas Skyriver <Hippogryph Master> | 176.4 | 1309.8 | 190.2 |
| `OldHillsbradFoothills` | near Glasshide Gazer | -8404.3 | -4070.6 | -208.6 |
| `Onyxia'sLair` | near Snake | -4708.3 | -3727.6 | 54.6 |
| `Orgrimmar` | Innkeeper Gryshka <Innkeeper> | 1629.4 | -4373.4 | 31.3 |
| `RagefireChasm` | Innkeeper Gryshka <Innkeeper> | 1811.8 | -4410.5 | -18.5 |
| `Ratchet` | Bragok <Flight Master> | -956.7 | -3754.7 | 5.3 |
| `RazorfenDowns` | near Death's Head Geomancer | -4657.3 | -2519.3 | 81.1 |
| `RazorfenKraul` | near Razorfen Servitor | -4470.3 | -1677.8 | 81.4 |
| `RazorHill` | Innkeeper Grosk <Innkeeper> | 326.8 | -4706.6 | 15.4 |
| `Sen'jinVillage` | Zjolnir <Raptor Handler> | -813.1 | -4880.1 | 19.0 |
| `Shadowglen` | near Conservator Ilthalaine | 10334.0 | 833.9 | 1326.1 |
| `ShadowpreyVillage` | Innkeeper Sikewa <Innkeeper> | -1664.8 | 3091.7 | 30.6 |
| `ShadyRestInn` | near Hecklefang Stalker | -3707.8 | -2530.4 | 68.3 |
| `Silithus` | near Stonelash Pincer | -7426.9 | 1005.3 | 1.1 |
| `SplintertreePost` | Vhulgra <Wind Rider Master> | 2270.9 | -2538.2 | 93.9 |
| `SteamwheedlePort` | near Haughty Modiste | -6908.1 | -4801.4 | 8.2 |
| `StonetalonMountains` | near Rabbit | 1570.9 | 1031.5 | 138.0 |
| `StonetalonPeak` | Teloren <Hippogryph Master> | 2678.4 | 1497.5 | 233.9 |
| `SunRockRetreat` | Innkeeper Jayka <Innkeeper> | 966.1 | 926.5 | 104.6 |
| `TalonbranchGlade` | Mishellena <Hippogryph Master> | 6209.5 | -1927.0 | 569.4 |
| `TalrendisPoint` | Jarrodenus <Hippogryph Master> | 2735.1 | -3867.4 | 98.7 |
| `Tanaris` | near Scorpid Dunestalker | -7931.2 | -3414.3 | 80.7 |
| `Teldrassil` | near Strigid Screecher | 10111.3 | 1557.7 | 1324.3 |
| `Thalanaar` | Thyssiana <Hippogryph Master> | -4525.6 | -791.4 | -42.4 |
| `TheBlackMorass` | near Hazzali Swarmer | -8734.3 | -4230.1 | -209.5 |
| `TheCrossroads` | Innkeeper Boorand Plainswind <Innkeeper> | -452.8 | -2650.8 | 95.5 |
| `TheForgottenCoast` | near World Trigger | -4347.5 | 2415.1 | 8.0 |
| `Theramore` | Innkeeper Janene <Innkeeper> | -3641.3 | -4358.9 | 8.4 |
| `TheRuinsOfAhn'Qiraj` | near Colossal Anubisath Warbringer | -8409.8 | 1499.1 | 27.7 |
| `TheScarabWall` | near Kaldorei Infantry | -8098.7 | 1525.2 | 2.8 |
| `TheTempleOfAhn'Qiraj` | near Brood of Nozdormu | -8240.1 | 1991.3 | 129.1 |
| `ThousandNeedles` | near Pesterhide Hyena | -4969.0 | -1726.9 | -62.1 |
| `ThunderBluff` | Innkeeper Pala <Innkeeper> | -1277.4 | 124.8 | 131.3 |
| `TimbermawHold` | near Nafien | 6808.7 | -2091.1 | 625.0 |
| `Un'GoroCrater` | near Stone Guardian | -7943.2 | -2119.1 | -218.3 |
| `ValleyOfTrials` | near Raider Jhash | -601.3 | -4296.8 | 37.8 |
| `Valor'sRest` | near Layo Starstrike | -6382.7 | -291.9 | -3.1 |
| `Valormok` | Kroum <Wind Rider Master> | 3608.6 | -4414.4 | 113.0 |
| `WailingCaverns` | Devrak <Wind Rider Master> | -731.6 | -2218.4 | 17.0 |
| `Winterspring` | Yugrek <Wind Rider Master> | 6759.2 | -4419.6 | 763.2 |
| `Zoram'garOutpost` | Andruk <Wind Rider Master> | 3376.9 | 1013.0 | 3.3 |
| `Zul'Farrak` | near Sandfury Firecaller | -6801.2 | -2893.0 | 9.0 |

### Ahn'Qiraj Temple (1)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `aq40` | near Obsidian Eradicator | -8213.5 | 2016.0 | 129.1 |

### Alterac Valley (4)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `AlteracValley` | near Field Marshal Teravaine | -215.7 | -309.4 | 6.7 |
| `AlteracValleyAlliance` | near Stormpike Battleguard | 883.2 | -489.4 | 96.8 |
| `AlteracValleyHorde` | near Horde Spirit Guide | -818.2 | -623.0 | 54.1 |
| `av` | near Field Marshal Teravaine | -215.7 | -309.4 | 6.7 |

### Arathi Basin (4)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `ab` | near Cleo | 1054.9 | 1055.2 | -48.2 |
| `ArathiBasin` | near Cleo | 1017.2 | 1040.6 | -44.9 |
| `ArathiBasinAlliance` | near Alliance Spirit Guide | 1308.7 | 1306.0 | -9.0 |
| `ArathiBasinHorde` | near Horde Spirit Guide | 686.1 | 683.2 | -12.9 |

### Azshara Crater (1) — unfinished vanilla map, never released — terrain exists, content does not

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `AzsharaCrater` | — | 128.2 | 135.1 | 236.1 |

### Blackfathom Deeps (1)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `bfd` | near Murkshallow Snapclaw | -151.9 | 107.0 | -39.9 |

### Blackrock Depths (2)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `brd` | near Slave | 458.3 | 26.5 | -70.7 |
| `MoltenCore` | near Fireguard Destroyer | 1126.6 | -459.9 | -102.5 |

### Blackrock Spire (3)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `BlackwingLair` | near Rage Talon Dragon Guard | 164.8 | -475.3 | 116.8 |
| `lbrs` | near Scarshield Spellbinder | 78.2 | -239.3 | 55.3 |
| `ubrs` | near Rage Talon Dragonspawn | 138.7 | -318.2 | 71.0 |

### Blackwing Lair (1)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `bwl` | near Blackwing Trigger | -7664.8 | -1100.9 | 399.7 |

### Deadmines (1)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `deadmines` | near Rat | -16.4 | -383.1 | 61.8 |

### Dire Maul (3)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `dmeast` | near Squirrel | -201.1 | -328.7 | -2.7 |
| `dmnorth` | near Snake | 255.2 | -16.1 | -2.6 |
| `dmwest` | near Petrified Treant | -67.4 | 163.3 | -3.5 |

### Emerald Dream (4) — unreleased developer map — terrain only

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `EmeraldDream` | — | -366.1 | 3097.9 | 92.3 |
| `EmeraldForest` | — | 2732.9 | -3319.6 | 101.3 |
| `EmeraldStatue` | — | 2781.6 | 3006.8 | 23.2 |
| `VerdantFields` | — | -2128.1 | -1005.9 | 132.2 |

### Gnomeregan (1)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `gnome` | near Viscous Fallout | -332.2 | -2.3 | -150.9 |

### Maraudon (2)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `maraorange` | near Spirit of Veng | 1019.7 | -458.3 | -43.4 |
| `marapurple` | near Poison Sprite | 751.3 | -606.4 | -33.2 |

### Molten Core (1)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `mc` | near Molten Giant | 1082.0 | -474.6 | -107.8 |

### Naxxramas (1)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `nax` | near Maggot | 3021.6 | -3403.0 | 298.2 |

### Onyxia's Lair (1)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `onyxia` | near Onyxian Warder | 29.2 | -71.3 | -8.2 |

### Ragefire Chasm (1)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `rfc` | near Earthborer | 3.8 | -14.8 | -17.8 |

### Razorfen Downs (1)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `rfd` | near Black Rat | 2592.6 | 1107.5 | 51.3 |

### Razorfen Kraul (1)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `rfk` | near Razorfen Warrior | 1943.0 | 1544.6 | 82.0 |

### Ruins of Ahn'Qiraj (1)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `aq20` | near Qiraji Gladiator | -8437.7 | 1516.9 | 31.9 |

### Scarlet Monastery (4)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `smarmory` | near Scarlet Soldier | 1610.8 | -323.4 | 18.7 |
| `smcath` | near Scarlet Myrmidon | 855.7 | 1321.5 | 18.7 |
| `smgy` | near Scarlet Sentry | 1702.0 | 1053.5 | 18.5 |
| `smlib` | near Scarlet Gallant | 255.3 | -209.1 | 18.7 |

### Shadowfang Keep (1)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `sfk` | near Black Rat | -229.1 | 2109.2 | 76.9 |

### Stratholme (1)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `strat` | near Skeletal Guardian | 3387.9 | -3380.3 | 142.8 |

### Sunken Temple (1)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `st` | near Snake | -319.2 | 99.9 | -131.8 |

### Testing (1) — **avoid:** developer test map with no terrain in this client — nothing was extracted for it, so there is nothing to stand on

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `ScottTest` | — | -0.3 | 0.1 | -100.5 |

### Uldaman (1)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `ulda` | near Stonevault Rockchewer | -226.8 | 49.1 | -46.0 |

### Wailing Caverns (1)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `wc` | near Disciple of Naralex | -163.5 | 132.9 | -73.7 |

### Warsong Gulch (4)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `WarsongGulch` | near Horde Spirit Guide | 1235.5 | 1427.1 | 309.7 |
| `WarsongGulchAlliance` | near Alliance Spirit Guide | 1526.0 | 1481.7 | 352.0 |
| `WarsongGulchHorde` | near Horde Spirit Guide | 930.9 | 1431.6 | 345.5 |
| `wsg` | near Alliance Spirit Guide | 1304.6 | 1455.9 | 317.7 |

### Zul'Gurub (1)

| `.tele` name | Location | X | Y | Z |
| --- | --- | ---: | ---: | ---: |
| `zg` | near Snake | -11916.9 | -1248.4 | 92.5 |

---

*Generated 13 September 2026 from `classicmangos.game_tele` (269 rows). Location labels are inferred from nearby NPC spawns; coordinates are read directly from the table.*
