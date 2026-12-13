# Kept pictures: the replacement log

Each line is one picture kept on purpose with `bash tests/picture/run_picture.sh --keep <view> --reason "..."` (period rendering story 013; ADR-0002 Validation 1: kept pictures are replaced only with a written reason). A normal run never writes here.

- 2026-12-13 `stand_in_corridor`: First kept picture of the stand-in corridor (story 013): the look test's yardstick held (two draws, worst 1 step or less). (drawn 960x540 by gl_compatibility on llvmpipe (LLVM 20.1.2, 256 bits); yardstick: two draws, mean 0.000, worst 0)
- 2026-12-13 `torch_corridor`: First kept picture of the torch view (story 017): the stand-in corridor lit only by the party torch through the shared light(), strength 1.5, reach 8 m. (drawn 960x540 by gl_compatibility on llvmpipe (LLVM 20.1.2, 256 bits); yardstick: two draws, mean 0.000, worst 0)
- 2026-12-13 `torch_corridor`: Re-kept: the stand-in corridor now carries face normals (lit shaders need them); the torch pool lit the floor and both walls. (drawn 960x540 by gl_compatibility on llvmpipe (LLVM 20.1.2, 256 bits); yardstick: two draws, mean 0.000, worst 0)
- 2026-12-13 `torch_corridor`: Story 015: the place's sun and a baked shade of 0.30 are in, so the far end of the corridor falls to the shadow tone instead of black (art-director note, story 017). (drawn 960x540 by gl_compatibility on llvmpipe (LLVM 20.1.2, 256 bits); yardstick: two draws, mean 0.000, worst 0)
