# Required background artwork

Place the original supplied sky artwork at:

- `fantasy_veil_sky.jpg` — the attached source is 1536 × 864 (16:9).

The source image is lower resolution than the originally requested 1920 × 1080, but has the same 16:9 aspect ratio. Keep the original pixels and aspect ratio; the application uses aspect-cover to avoid stretching. Do not upscale or replace it with generated art.

Optional cached blur for Balanced glass quality:

- `fantasy_veil_sky_blur.jpg`

Until the original artwork is committed at the exact path above, Loading, Start, and Game Menu report a missing-asset error. Until the cached image is supplied, Balanced glass panels use a flat tint with a warning. High quality uses live screen-texture blur, and Low quality uses a flat tint.
