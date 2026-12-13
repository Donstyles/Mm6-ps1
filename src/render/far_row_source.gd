## What the render bridge asks each frame to switch the far picture (ADR-0020 Decision 3: "the far
## picture stops updating when no far-form bit and no open-air piece is in the row"). The real
## answer is `PieceCuller`'s, from the eye piece's row of the visibility table (place pipeline
## stories 022 and 076); a test hands a `FakeFarRowSource`. Read-only: it never changes what is
## drawn.
##
## Example:
## [codeblock]
## bridge.hand_far_row_source(culler)   # a FarRowSource
## [/codeblock]
@abstract class_name FarRowSource
extends RefCounted


## True when the eye's row holds a far-form bit or an open-air piece, so the far picture is seen
## and must update this frame; false underground, where the far pass is saved. Allocates nothing.
@abstract func far_picture_wanted() -> bool
