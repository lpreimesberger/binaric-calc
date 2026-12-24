# bcalc

A classic four-function calculator written in Binaric, drawn with [Copper](https://github.com/lpreimesberger/binaric-copper).

```sh
binaric project build --all
binaric-ui run dist/bcalc.bnr --root bcalc --width 320 --height 480
```

After editing sources: `binaric project import-dir lib && binaric store put app/bcalc.sexpr --name bcalc && binaric project test`.

Keys: `0-9 . + - * /` (also `x` and `,`), `%`, `c`/Escape to clear, Backspace, Enter or `=`.
`~` or the ± button changes sign.

Arithmetic is fixed point: 12 integer digits, 6 decimal places, rounded half up. It evaluates
left to right, like a pocket calculator (`2 + 3 * 4 =` is 20).

Copper was installed with `binaric pkg get` as described in its README; `keys/` holds its public keys.
