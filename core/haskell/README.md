<!--
SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
SPDX-License-Identifier: MIT
-->

# Haskell development guides

[Engineering standards](../README.md)

The tool profiles and execution records below describe the configurations in which the examples were checked.
Run the [documentation checks][local-checks] when changing these guides.

Use these guides for pure computations and for boundaries such as protocol readers, file writers and foreign calls.
Kowainik supplies the editorial base; the Haskell 2010 Report and GHC 9.4.7 manual define language behavior.
Local controls govern acceptance. The [source register](haskell-code-standard.md#sources) records precedence
and revisions. Assess each implementation against its own build, test and refinement evidence.

For a first library, declare the GHC and Cabal profile, keep effects at the boundary and exercise empty,
invalid and maximum inputs with `cabal test` in that package. Teams adopting individual rules can begin there.
Full conformance to the formal verifier profile requires [Liquid Haskell auditing of every owned function](haskell-code-standard.md#hstyle-liquid-001)
and a [mathematical statement above each theorem or formal-property function](haskell-code-standard.md#hstyle-math-001).
These requirements include existing, private, local and generated code.
A refinement check on one module covers only the functions included in that run.

| Guide | Responsibility |
| --- | --- |
| [Haskell code standard](haskell-code-standard.md) | Language profile, interfaces, evaluation, failures, arithmetic and foreign calls |
| [Haskell documentation](haskell-documentation.md) | Haddock modules, declarations, contracts and examples |
| [Common Haskell pitfalls](haskell-common-pitfalls.md) | Failure scenarios, prevention, regression designs and conditional CWE mappings |
| [Haskell module architecture](haskell-module-architecture.md) | Pure model, import pipeline, execution and dependency boundaries |
| [Haskell compliance and assurance](haskell-compliance.md) | Rule evidence, tool coverage, exceptions and acceptance |
| [Haskell testing and formal evidence](test/haskell-tests-formal.md) | Properties, state machines, refinements and proof-producing execution |

A reference package can use Haskell2010 with `CPP` in its refinement module, Fourmolu 0.21.0.0 and HLint
3.10. QuickCheck and Hedgehog supply designs for property tests. Record which dependencies actually ran.
An adapter that exchanges files or starts a process has different obligations from a direct FFI binding.
Run the engine checks in the owning package and the [documentation checks][local-checks] for these guides.

## Review example

When a decoded length becomes a bounded count, check the target range before conversion. A successful
parse alone leaves negative or oversized values admissible. Test the largest accepted count and its immediate
successor. [Language and interface contracts](haskell-code-standard.md)

Both alternatives use this measure to distinguish an accepted count from a rejected input.

```haskell
import Data.Word (Word16)

-- | Whether an optional value is present.
{-@ measure hasCount @-}
hasCount :: Maybe item -> Bool
hasCount Nothing = False
hasCount (Just _) = True
```

**Counterexample.** Converting before checking the bounds maps 65536 to zero and accepts it.

```haskell
-- | Decode a count in the closed interval from 0 to 65535.
-- Values outside the interval have no representation.
{-@ decodeCount :: n:Integer
      -> {v:Maybe Word16 | hasCount v <=> (0 <= n && n <= 65535)} @-}
decodeCount :: Integer -> Maybe Word16
decodeCount n = Just (fromInteger n)
```

**Example.** Guard the conversion in the input domain. The outcomes for 65535, 65536 and minus one are
`Just 65535`, `Nothing` and `Nothing`, respectively.

```haskell
-- | Decode a count in the closed interval from 0 to 65535.
-- Values outside the interval have no representation.
{-@ decodeCount :: n:Integer
      -> {v:Maybe Word16 | hasCount v <=> (0 <= n && n <= 65535)} @-}
decodeCount :: Integer -> Maybe Word16
decodeCount n
  | n < 0 || n > 65535 = Nothing
  | otherwise = Just (fromInteger n)
```

The refinement above constrains the presence of a result. To check its value as well, test
`fmap toInteger (decodeCount n) == Just n` throughout the accepted range. A decoder that always
returns `Just 0` for valid input fails this check at 1. The [reservation example](haskell-documentation.md#complete-module)
shows how to express a successful operation's exact effect in its refinement.

[local-checks]: ../../README.md#run-the-checks

<!-- EOF -->

