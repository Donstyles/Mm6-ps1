## Seeded slow value noise for the terrain (place pipeline story 023): a lattice of hashed values
## smoothly blended, always from 0 to 1, the same for one seed at any point in any order. Pure
## functions only: no state, no global generator, no clock (ADR-0001 Guidelines: chance comes from
## `seed_for` only; the seed handed in is one `seed_for` value).
##
## Example: `var n := PlaceTerrainNoise.value(x / 36.0, z / 36.0, PlaceTerrainNoise.seed32(start))`.
class_name PlaceTerrainNoise
extends RefCounted

## The low 32 bits.
const MASK: int = 0xFFFFFFFF
## The lattice hash's primes (each under 2^31, so no product passes 2^63).
const PRIME_X: int = 374761393
const PRIME_Z: int = 668265263
const PRIME_MIX: int = 1274126177
## One over 2^32.
const SCALE: float = 1.0 / 4294967296.0


## Folds a `seed_for` value to the 32 bits the lattice hash takes.
static func seed32(seed_value: int) -> int:
	return (seed_value ^ (seed_value >> 32)) & MASK


## Returns the noise at (`x`, `z`), in lattice squares, for a 32-bit `seed_bits`: from 0 to 1.
static func value(x: float, z: float, seed_bits: int) -> float:
	var fx: float = floorf(x)
	var fz: float = floorf(z)
	var ix: int = int(fx)
	var iz: int = int(fz)
	var tx: float = x - fx
	var tz: float = z - fz
	tx = tx * tx * tx * (tx * (tx * 6.0 - 15.0) + 10.0)
	tz = tz * tz * tz * (tz * (tz * 6.0 - 15.0) + 10.0)
	var hx0: int = (ix & MASK) * PRIME_X
	var hx1: int = ((ix + 1) & MASK) * PRIME_X
	var hz0: int = (iz & MASK) * PRIME_Z + seed_bits
	var hz1: int = ((iz + 1) & MASK) * PRIME_Z + seed_bits
	var a: int = (hx0 + hz0) & MASK
	a = ((a ^ (a >> 13)) * PRIME_MIX) & MASK
	var b: int = (hx1 + hz0) & MASK
	b = ((b ^ (b >> 13)) * PRIME_MIX) & MASK
	var c: int = (hx0 + hz1) & MASK
	c = ((c ^ (c >> 13)) * PRIME_MIX) & MASK
	var d: int = (hx1 + hz1) & MASK
	d = ((d ^ (d >> 13)) * PRIME_MIX) & MASK
	var va: float = float(a ^ (a >> 16)) * SCALE
	var vb: float = float(b ^ (b >> 16)) * SCALE
	var vc: float = float(c ^ (c >> 16)) * SCALE
	var vd: float = float(d ^ (d >> 16)) * SCALE
	var near: float = va + (vb - va) * tx
	var far: float = vc + (vd - vc) * tx
	return clampf(near + (far - near) * tz, 0.0, 1.0)
