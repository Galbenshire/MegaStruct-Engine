The Room Editor in GMS2 makes use of layers to control the order at which instances are drawn.
In-game though, we go more specific, and make use of the depth variable present on objects.
To keep things consistent, there's a depth hierarchy for rooms designated as levels.

It is recommended you duplicate `lvlLevelTemplate` when making a new level.
That way, you'll have the layers set up as intended.

==== DRAW ORDER ====

=== Draw Begin

=== Draw
- System (0)
    * HUD (0)
    * Mapper (0)
- Fader (100)
    * Damage Popups (110)
- Entities (200)
    * Effects (200)
    * Player (+ Projectiles) (250)
    * Enemies (+ Projectiles) (260)
    * Neutral (260)
- Transitions (300)
    * Section Transitions (300)
    * Trigger Zones (300)
- Sections (310)
- Collisions (320)
- Section Grid (330)
- Backgrounds & Tilemaps (400+)

=== Draw End
- System (0)
    * Boundary Break Debug (0)
    * FPS Display (0)
    * Screen Flashes (0)
- Fader (100)
    * Screen Fades (100)
    * Section Switch Fades (100)
    * Pause Menu (120)
- Entities (200)
    * Player Weapon Icon (250)