# Shiori Text

Shiori Text is an OFL 1.1 derivative of [LXGW WenKai Lite v1.530](https://github.com/lxgw/LxgwWenKai-Lite/tree/b712c83d98acf977bacfb7fb010207802808bda9/fonts/TTF). The Regular and Medium files each retain all 26,115 glyphs and the original 25,694 Unicode mappings and 41 variation-sequence mappings. The OpenType `post` table uses version 3.0 to omit PostScript glyph names. The internal family name has changed to comply with the upstream reserved names. The Flutter family key `LXGWWenKai` stays stable for existing applications.

The preparation script places Han glyphs with shared byte sequences close together so APK compression can reuse those sequences. It changes internal glyph IDs only for individually mapped glyphs outside the layout tables, variation sequences, composites and their components. It groups common UI characters and the glyphs that FreeType reads for automatic hinting to keep memory-mapped font pages close together. It updates the Unicode mappings, offsets and both sets of metrics in the same pass. Each face has its own glyph order. Applications should select characters by Unicode and weight.

The library ships the generated fonts directly. Flutter builds require no font tooling or downloads. To verify the committed files, use Python 3.12 with FontTools and a local checkout of the linked upstream revision.

```sh
python3 -m pip install fonttools==4.61.1
python3 tool/prepare_shiori_text.py /path/to/LxgwWenKai-Lite/fonts/TTF --check
```

Run the same command without `--check` to regenerate the two files. The script checks the source hashes, compares every glyph record byte for byte and verifies Unicode and variation mappings, horizontal and vertical metrics, and OpenType layout after reordering.

[NOTICES](../../NOTICES) contains the original copyright notices and license terms for [LXGW WenKai Lite](https://github.com/lxgw/LxgwWenKai-Lite/blob/b712c83d98acf977bacfb7fb010207802808bda9/OFL.txt) and [Playfair Display](https://github.com/google/fonts/blob/d50d12f162efc7bde4ce60f64b03949c56c9f317/ofl/playfairdisplay/OFL.txt).
