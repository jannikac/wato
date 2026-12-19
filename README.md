# What Are the Odds Mod for Minecraft Fabric

![Modrinth]([https://img.shields.io/modrinth/dt/:f19Wo02n](https://modrinth.com/mod/what-are-the-odds))

## Overview

The "What Are the Odds" mod is a fun and engaging addition to Minecraft that brings a new layer of excitement to the
game. The mod can be used client or server side.

## Features

- Challenge another player to a round of What are the Odds.

### Usage

- `/odds` — opens an interactive dialog (via Minecraft's dialog UI) that walks you through challenging a
  player, accepting a challenge, or submitting your guess, depending on your current state.
- `/odds challenge <Player Name> <Message>` — challenge a player directly via command.
- `/odds respond <Number>` — accept a challenge and set the odds limit directly via command.
- `/odds guess <Number>` — submit your secret number directly via command (equivalent to typing the number
  in chat).
- `/odds cancel` — cancel a challenge you're currently part of (as challenger or opponent, accepted or not)
  and notify the other player. Also happens automatically if either player disconnects.

## Installation

1. **Install Fabric Loader:** Make sure you have Fabric Loader installed for your Minecraft version.
2. **Install the Fabric API**: Make sure to install the Fabric API Fabric mod.

2. **Download the Mod:** Download the latest version of the "What Are the Odds" mod from the releases section.

3. **Place in Mods Folder:** Move the downloaded mod JAR file into the "mods" folder in your Minecraft installation
   directory.

4. **Launch Minecraft:** Start the Minecraft launcher, select the Fabric profile, and launch the game.

## Compatibility

The "What Are the Odds" mod is designed for Minecraft Fabric and is compatible with other Fabric mods.

## Feedback and Support

If you encounter any issues or have suggestions for improvement, please visit
the Issues section.

## Versions

Each Minecraft version has its own branch. `main` always targets the newest Minecraft version; new features and
fixes land there. Older versions live on frozen `mcX.Y` branches that only get backports and releases.

| Branch   | Minecraft |
|----------|-----------|
| `main`   | 26.4.1    |
| `mc26.3` | 26.3      |
| `mc26.2` | 26.2      |
| `mc26.1` | 26.1.2    |

Which Minecraft version a branch builds for comes only from that branch's own files:

- `gradle.properties`: `minecraft_version`, `fabric_api_version`, `loom_version`, `mod_version`
- `src/main/resources/fabric.mod.json`: the `"minecraft"` dependency (written by hand per branch)

Branches differ only in those version lines; all code changes are shared.

### When a new Minecraft version comes out

1. While `main` still targets the current version, freeze it in a branch, e.g. for 26.4:
   ```bash
   git branch mc26.4
   git push -u origin mc26.4
   ```
2. On `main`, update `minecraft_version`, `fabric_api_version`, `loom_version` (if needed) and the `"minecraft"`
   dependency in `fabric.mod.json`. Commit as `update for mc X.Y`.
   - Look up versions at https://fabricmc.net/develop, or via `https://meta.fabricmc.net/v2/versions/game` and
     `https://maven.fabricmc.net/net/fabricmc/fabric-api/fabric-api/maven-metadata.xml`.
   - Loom 1.18 can't parse 26.4's version metadata, so 26.4 needs `loom_version=1.19-SNAPSHOT`. Loom 1.20 needs
     Gradle ≥ 9.9 and the wrapper is 9.8.1.
   - Check the `fabricloader` dependency of the new Fabric API and raise `loader_version` if needed (Fabric API
     0.170 for 26.4.1 needs loader ≥ 0.20.0), otherwise `runClient`/`runServer` fail.
   - If you forget the `fabric.mod.json` dependency, the jar builds but the server refuses to load it.
3. Add the new branch to the table above.

### Porting fixes to older branches

Commit on `main`, then cherry-pick onto each branch that should get it:

```bash
git checkout mc26.2 && git cherry-pick <commit>
```

If `gradle.properties` conflicts (the version lines sit next to other properties), keep the branch's own Minecraft,
Fabric API, Loom and mod versions and take the rest of the change.

## Development

### Building

`.jar` files are automatically built through the GitHub action. You can build the `.jar` by cloning the repo and
running the build gradle task.

#### Building manually

The build needs JDK 25. On Nix, `shell.nix` provides it (flakes not required):

```bash
nix-shell --run './gradlew build'
```

Otherwise, with JDK 25 installed:

```bash
./gradlew build
```

### Releasing

Releases are cut with `release.sh`, which keeps the version in `gradle.properties`, the git tag, and the
published jar/Modrinth listing all in sync in one step. This is the only supported way to cut a release —
tagging manually will desync `mod_version` from the tag (as happened with `v1.1.0`/`v1.1.1`).

Run it on the branch of each Minecraft version you want to release:

```bash
git checkout mc26.3 && ./release.sh v1.1.4   # -> tag v1.1.4+mc26.3
git checkout main   && ./release.sh v1.1.4   # -> tag v1.1.4+mc26.4.1 (whatever main targets)
```

This:
1. Refuses to run if the working tree isn't clean, or if the tag already exists.
2. Builds the full version string from the given version and the current branch's `minecraft_version`
   (e.g. `v1.1.4` + `26.4.1` → tag `v1.1.4+mc26.4.1`, `mod_version=1.1.4+mc26.4.1`, jar `wato-1.1.4+mc26.4.1.jar`).
   `mod_version` has no leading `v` because Fabric Loader requires strict SemVer.
3. Updates `mod_version` in `gradle.properties` and commits it (or prints "nothing to commit" if it's already
   right), tags the commit, and pushes the branch and the tag.

`release.sh` does a plain `git push`, so each branch needs an upstream first (`git push -u origin <branch>` once).

Pushing the tag triggers `build-and-release.yml`. It checks out the tagged commit, so it builds with that branch's
versions, takes the jar version from the tag with the leading `v` stripped, attaches the jar to a GitHub release,
and publishes it to Modrinth.

The version must be in `vX.X.X` form — bare `X.X.X` (no leading `v`) is rejected.
