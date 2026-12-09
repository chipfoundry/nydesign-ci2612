[![verification](../../actions/workflows/verification.yaml/badge.svg)](../../actions/workflows/verification.yaml)
[![tt_datasheet](../../actions/workflows/tt_datasheet.yaml/badge.svg)](../../actions/workflows/tt_datasheet.yaml)
[![gds](../../actions/workflows/gds.yaml/badge.svg)](../../actions/workflows/gds.yaml)
[![precheck](../../actions/workflows/precheck.yaml/badge.svg)](../../actions/workflows/precheck.yaml)

# NYDesign CI2612

Dedicated Tiny Tapeout chip for NYDesign on the ChipFoundry [CI2612](https://platform.chipfoundry.io/status/ci2612) shuttle (SKY130 / openframe). Platform project: [NYDesign CI2612](https://admin.chipfoundry.io/projects/2ce79158-b771-447f-a93a-689a2120d15d).

Student tiles are listed in `projects.txt` (Fall 2026 Chip Design Tapeout Submissions). Shuttle id is `ci2612`, not `ttsky26d`.

To learn about the chip's architecture, see the [multiplexer documentation](https://github.com/TinyTapeout/tt-multiplexer/blob/main/docs/INFO.md). To rebuild, see [BUILDING.md](BUILDING.md).

## Required macros

`projects.txt` must include:

- `https://github.com/TinyTapeout/tt-chip-rom`
- `https://github.com/TinyTapeout/ttsky26d-factory-test`

## Ingesting student projects

```bash
python3 process_tt_project.py <github_url>
```

See `PROCESS_TT_PROJECT_README.md` and `GET_PROJECT_README.md`.
