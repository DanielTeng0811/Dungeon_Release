# Final Project: Dungeon

**Release: Monday, December 14, 2026, 13:30 · Due: Friday, December 25, 2026, 23:59** (tentative)

**Warning:** do not submit code that an AI generated in one go. In the Week 17 demo the TAs will ask you to explain every function you submit. If you cannot explain your own code, it counts as not your work. Build the project part by part, and make sure you understand each part before moving on.

In this project you write a text-based RPG in C: the player explores a dungeon, picks up items, fights monsters, trades with NPCs, and defeats the boss at the exit. C has no classes, so you build the object hierarchy with **structs and function pointers**.

**Read the full spec in [`Dungeon_Spec.pdf`](Dungeon_Spec.pdf)**: what to implement in each part, the report questions, grading, the demo, and submission. This README only covers setup, the repository and the rules.

## Setup

You need a C compiler (`gcc` or `clang`) and `make`. On Windows, use MinGW (`mingw32-make`, then run `dungeon.exe`) or WSL.

```bash
git clone https://github.com/DanielTeng0811/Dungeon.git
cd Dungeon
make
./dungeon                 # play
./dungeon --seed 42       # fixed seed: the random events are the same every run
```

Without `make`:

```bash
gcc -std=c11 -Wall -Wextra -Isrc -Isrc/core -Isrc/entities -Isrc/world -o dungeon src/*.c src/*/*.c
```

The template compiles as-is. Until you implement Part 1 of the spec, it prints `dungeon_create_player() is not implemented yet.`

### The repository

```text
Dungeon/
├── Dungeon_Spec.pdf            the full spec
├── Makefile
└── src/
    ├── main.c                  handles --seed and --echo (do not change)
    ├── core/                   provided, no changes needed
    │   ├── object.h/.c         the parent Object, object_trigger(), object_destroy()
    │   ├── io.h/.c             read_line(), read_option()
    │   └── rng.h/.c            rng_range(), rng_chance()
    ├── entities/
    │   ├── item.h/.c           Part 1, Part 3 (item_create() is the example)
    │   ├── game_character.h/.c Part 1
    │   ├── player.h/.c         Parts 1–3
    │   ├── monster.h/.c        Part 2
    │   └── npc.h/.c            Part 2
    └── world/
        ├── room.h/.c           Part 1, Part 3
        ├── dungeon.h/.c        Parts 1–3: the game loop and the map
        └── record.h/.c         optional: save / load
```

You may rename functions, change signatures, and add files and fields, as long as you follow the rules below.

### Objects in C

A child struct "inherits" its parent by putting it as the **first member**. A struct has the same address as its first member, so an `Item *` can be used as an `Object *` and back:

```c
struct Item {
    Object base;              /* must be the FIRST member */
    int health, attack, defense;
};

Item *sword = item_create("Iron Sword", 0, 12, 0);
Object *obj = &sword->base;    /* Item*   -> Object* */
Item *same  = (Item *)obj;     /* Object* -> Item*, only if it really is an Item */
```

```text
Object                    trigger_event does:
├── Item                  get picked up
└── GameCharacter
    ├── Player            show the status
    ├── Monster           start a fight
    └── NPC               talk and trade
```

`Object` holds a function pointer `trigger_event`. Each `*_create()` stores its own function there, so the caller does not need to know what the object is:

```c
object_trigger(room->objects[i], &player->base.base);   /* runs the right trigger_event */
```

<!--
Design references for the sample dungeon:
- Exit boss: the Arch-Illager from Minecraft Dungeons.
- Merchant NPC: modeled on Akara, the healer in Diablo II: Resurrected. She sells potions and gives the player a short hint about the next room.
- Chests: like the loot chests in Minecraft Dungeons. Each chest is one more object in the room, and the room does not need to know what it contains.
- Swamp room: the Soggy Swamp of Minecraft Dungeons. The player moves slowly and the water can poison them.
- Desert room: the Lut Gholein desert of Diablo II: Resurrected, with sandstorms and a rare oasis.
- Turn order: as in Diablo II: Resurrected, poison damage is applied on every tick before life regeneration.
- Report: the overview and the Part 3 design section name these games as the design references, and say what was taken from each.
-->

### Rules

A project that breaks these rules is not graded.

1. `Item`, `Player`, `Monster` and `NPC` inherit from `Object` / `GameCharacter` by putting the parent struct as the first member.
2. Interactions with objects in a room go through `object_trigger()`. Do not use a `switch (obj->tag)` or an `if` chain to pick the interaction code. Using `tag` only for menu text ("Talk to" or "Pick up") is fine.
3. Read all input with `read_line()` / `read_option()` (not `scanf`), and all randomness with `rng_range()` / `rng_chance()` (not `rand()`), so that the TAs can replay your game. When `read_option()` returns `'\0'`, the input has ended: exit the game.

---

## Submission

Upload `FP_<student_id>.zip` to E3, including your code, report, video, and your AI chat logs in `ai_use_log.md`. The exact structure is in the spec. Before you submit, check that it builds and replays from a clean copy:

```bash
make clean && make
./dungeon --seed $(cat demo_seed.txt) --echo < demo_input.txt
```

The demo in Week 17 is required: if you do not come to the demo, you get 0 for the whole project.

**No plagiarism! Any plagiarism will get 0 score.**
