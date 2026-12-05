# Notes

## Reproduction

With `arrayFormat: 'brackets'`, round-tripping `dataA` (issue #241) produced three `incidents` entries with duplicate `open` keys instead of one object whose `open` array contains both `damaged` and the nested `lost` object.

Query shape:

- `incidents[]=cold`
- `incidents[][open][]=damaged`
- `incidents[][open][][lost][]=red` / `green`

Nested `incidents[][open]…` segments are parsed into an array whose element 0 is always an object. When `incidents` already has a primitive at index 0 (`cold`), `merge` used to append a new top-level element instead of merging into the existing object slot at index 1.

## Fix

In `lib/utils.js` `merge`, when merging two arrays and the source object at an occupied index cannot merge with a primitive at that index, merge into the rightmost existing object element in the target array (or append if none).

## Verification

- `npm test` passes (lint + coverage thresholds).
- Added regression test in `test/parse.js` for #241 and `incidents[]=1&incidents[][x]=2`.