# klattsch for Godot 4

An editor addon that bakes dialog lines to WAV with
[klattsch](https://github.com/tgies/klattsch), a primitive parallel-formant
speech synthesizer (late-70s / early-80s tier). Comes with a demo project you
can open and run.

## How it works

You keep a CSV of lines, and the addon renders one WAV per line into
`res://voice/`. The exported game contains only the WAV files. Baking requires
[Node.js](https://nodejs.org/) because the addon runs `npx klattsch`.

## Install

Copy `addons/klattsch/` into your project and enable the plugin in
**Project > Project Settings > Plugins**.

## Use

1. Put a `voice_lines.csv` at your project root:

   ```csv
   id,voice,text
   guard_halt,b95 r180,HH AO L T . HH UW . G OW Z . DH EH R
   sung_goodnight,,bG2 G UH D . bC3 N AY T . r400 bE3 T R AE V AH L ER
   ```

   - **id**: output filename (`res://voice/<id>.wav`)
   - **voice**: klattsch directives prepended to the line; a character's
     consistent voice. `b` base pitch (Hz or a note name like `bC3`), `r` rate
     in ms per phoneme, `v`/`w` vibrato, `h` breath, `s` formant scale.
   - **text**: an [ARPABET](https://en.wikipedia.org/wiki/ARPABET) phoneme
     string. Full syntax in the
     [klattsch README](https://github.com/tgies/klattsch), and you can audition
     lines interactively at [klatts.ch/play](https://klatts.ch/play/).

2. **Project > Tools > Bake klattsch dialog**. New WAVs import automatically.

3. Play them like any sound:

   ```gdscript
   $AudioStreamPlayer.stream = load("res://voice/guard_halt.wav")
   $AudioStreamPlayer.play()
   ```

`KlattschBaker.bake()` is a plain static function, so you can also call it from
your own tool scripts or CI with custom paths. That is what
`test/bake_test.gd` does:

```bash
godot --headless -s test/bake_test.gd
```

## The demo

This repo is itself a Godot 4 project: open it in the editor and run it. A
button cycles through the baked lines in `voice/` (checked in, so the demo
works without Node).

## Web exports: live synthesis instead

A Godot web export can skip baking and synthesize at runtime through the
browser's audio stack with `JavaScriptBridge`:

```gdscript
if OS.has_feature("web"):
    JavaScriptBridge.eval("""
        import('https://esm.sh/klattsch@0.7.0').then(async (k) => {
            const ctx = new AudioContext();
            await ctx.audioWorklet.addModule('https://esm.sh/klattsch@0.7.0/formant-worklet.js');
            const node = new AudioWorkletNode(ctx, 'formant-processor');
            node.connect(ctx.destination);
            const { schedule } = k.compileString('b105 HH AH L OW');
            node.port.postMessage({ type: 'schedule', schedule });
        });
    """, true)
```

Note this plays outside Godot's audio buses (no bus effects apply). See
[klattsch/talking-npc](https://github.com/klattsch/talking-npc) for the plain
web version of this.

## English words instead of phonemes

The addon takes phoneme strings only. For English-to-phoneme lookup via the CMU
dictionary, bake with [klattsch/dialog-bake](https://github.com/klattsch/dialog-bake)
and point its output directory at `res://voice/`.

## License

MIT. If klattsch ends up in your game, a credit is appreciated:

> Speech synthesis by klattsch (https://klatts.ch)
