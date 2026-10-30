// Test addon for the topic 8 engine tests (research/08-engine-projectiles-and-sound.md).
// Not mod code: it exists only to measure engine behaviour. Every class is prefixed AGHT_.
// Used by: hook-projectile, grapple-gun-no-ammo, ai-hearing, hook-ground-item, vanilla-config-values.

class CfgPatches
{
    class aght_t08
    {
        name = "AGHT topic 8 engine test addon";
        author = "arma-grappling-hook research";
        units[] = {};
        weapons[] = {"AGHT_gun_A", "AGHT_gun_B"};
        requiredVersion = 2.18;
        requiredAddons[] = {"A3_Weapons_F"};
    };
};

class CfgAmmo
{
    class GrenadeHand;
    class G_40mm_HE;

    // Thrown hook, grenade simulation. Harmless, long fuse so it lands and rests before Explode.
    class AGHT_ammo_hook_grenadeSim: GrenadeHand
    {
        hit = 0;
        indirectHit = 0;
        indirectHitRange = 0;
        explosive = 0;
        explosionTime = 20;
        timeToLive = 30;
        explosionEffects = "";
        CraterEffects = "";
        dangerRadiusHit = -1;
        suppressionRadiusHit = -1;
        audibleFire = 0.5;
        visibleFire = 0.5;
        visibleFireTime = 1;
    };

    // Thrown hook, shell simulation (impact projectile, no fuse).
    class AGHT_ammo_hook_shellSim: G_40mm_HE
    {
        hit = 0;
        indirectHit = 0;
        indirectHitRange = 0;
        explosive = 0;
        explosionEffects = "";
        CraterEffects = "";
        timeToLive = 30;
        dangerRadiusHit = -1;
        suppressionRadiusHit = -1;
        audibleFire = 0.5;
        visibleFire = 0.5;
        visibleFireTime = 1;
    };

    // 40mm grapple round and its loudness variants for the ai-hearing test.
    class AGHT_ammo_hook_40mm: AGHT_ammo_hook_shellSim {};
    class AGHT_ammo_hook_40mm_af2: AGHT_ammo_hook_40mm { audibleFire = 2; };
    class AGHT_ammo_hook_40mm_af8: AGHT_ammo_hook_40mm { audibleFire = 8; };

    // Impact alert variant: same hook, explicit alert radius on landing.
    class AGHT_ammo_hook_40mm_danger10: AGHT_ammo_hook_40mm { dangerRadiusHit = 10; };

    // Grapple gun hook.
    class AGHT_ammo_gunhook: AGHT_ammo_hook_shellSim {};
};

class CfgMagazines
{
    class HandGrenade;
    class 1Rnd_HE_Grenade_shell;
    class CA_Magazine;

    class AGHT_mag_hook_grenadeSim: HandGrenade
    {
        scope = 2;
        displayName = "AGHT test hook (shotGrenade)";
        displayNameShort = "AGHT hook G";
        ammo = "AGHT_ammo_hook_grenadeSim";
        mass = 20;
    };
    class AGHT_mag_hook_shellSim: HandGrenade
    {
        scope = 2;
        displayName = "AGHT test hook (shotShell)";
        displayNameShort = "AGHT hook S";
        ammo = "AGHT_ammo_hook_shellSim";
        mass = 20;
    };

    class AGHT_mag_hook_40mm: 1Rnd_HE_Grenade_shell
    {
        scope = 2;
        displayName = "AGHT test 40mm hook (af 0.5)";
        displayNameShort = "AGHT 40 0.5";
        ammo = "AGHT_ammo_hook_40mm";
    };
    class AGHT_mag_hook_40mm_af2: AGHT_mag_hook_40mm
    {
        displayName = "AGHT test 40mm hook (af 2)";
        displayNameShort = "AGHT 40 2";
        ammo = "AGHT_ammo_hook_40mm_af2";
    };
    class AGHT_mag_hook_40mm_af8: AGHT_mag_hook_40mm
    {
        displayName = "AGHT test 40mm hook (af 8)";
        displayNameShort = "AGHT 40 8";
        ammo = "AGHT_ammo_hook_40mm_af8";
    };
    class AGHT_mag_hook_40mm_danger10: AGHT_mag_hook_40mm
    {
        displayName = "AGHT test 40mm hook (danger 10)";
        displayNameShort = "AGHT 40 D";
        ammo = "AGHT_ammo_hook_40mm_danger10";
    };

    // Grapple gun, approach A: one hook, kept in the gun when empty.
    class AGHT_mag_gunhook: CA_Magazine
    {
        scope = 2;
        displayName = "AGHT test gun hook";
        displayNameShort = "AGHT hook";
        ammo = "AGHT_ammo_gunhook";
        count = 1;
        deleteIfEmpty = 0;
        initSpeed = 80;
        mass = 10;
    };
};

class CfgMagazineWells
{
    // Vanilla 40x36 underbarrel well. Topic 10 owns the full list of wells.
    class UGL_40x36
    {
        AGHT_t08[] = {"AGHT_mag_hook_40mm", "AGHT_mag_hook_40mm_af2", "AGHT_mag_hook_40mm_af8", "AGHT_mag_hook_40mm_danger10"};
    };
};

class CfgWeapons
{
    class GrenadeLauncher;
    class Throw: GrenadeLauncher
    {
        muzzles[] += {"AGHT_muzzle_hook_grenadeSim", "AGHT_muzzle_hook_shellSim"};
        class ThrowMuzzle;
        class AGHT_muzzle_hook_grenadeSim: ThrowMuzzle
        {
            magazines[] = {"AGHT_mag_hook_grenadeSim"};
        };
        class AGHT_muzzle_hook_shellSim: ThrowMuzzle
        {
            magazines[] = {"AGHT_mag_hook_shellSim"};
        };
    };

    class hgun_P07_F;

    // Approach A: a real magazine of one round that script refills with setAmmo.
    class AGHT_gun_A: hgun_P07_F
    {
        scope = 2;
        scopeArsenal = 2;
        baseWeapon = "AGHT_gun_A";
        displayName = "AGHT test gun A (1-round magazine)";
        magazines[] = {"AGHT_mag_gunhook"};
        magazineWell[] = {};
        autoReload = 0;
    };

    // Approach B: no magazine at all; script fires on the fire key.
    class AGHT_gun_B: hgun_P07_F
    {
        scope = 2;
        scopeArsenal = 2;
        baseWeapon = "AGHT_gun_B";
        displayName = "AGHT test gun B (no magazine)";
        magazines[] = {};
        magazineWell[] = {};
    };
};

class CfgSounds
{
    // A vanilla file, so the addon carries no sound asset.
    class AGHT_t08_blip
    {
        name = "AGHT test blip";
        sound[] = {"A3\Sounds_F\sfx\blip1.wss", 3, 1, 100};
        titles[] = {};
    };
};
