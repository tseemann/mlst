[![CI](https://github.com/tseemann/mlst/actions/workflows/CI.yml/badge.svg)](https://github.com/tseemann/mlst/actions/workflows/CI.yml)
[![Version](https://img.shields.io/github/v/release/tseemann/mlst)](https://github.com/tseemann/mlst/releases)
[![License: GPL v2](https://img.shields.io/badge/License-GPL%20v2-blue.svg)](https://www.gnu.org/licenses/old-licenses/gpl-2.0.en.html)
![Don't judge me](https://img.shields.io/badge/Language-Perl_5-steelblue.svg)
[![Bioconda Downloads](https://img.shields.io/conda/dn/bioconda/mlst.svg)](https://anaconda.org/bioconda/mlst)

# mlst

<img src="mlst-logo.jpg" alt="mlst logo" width="128" align="right" />

Scan genome assembly files against traditional 
PubMLST typing schemes, with automatic scheme
detection and novel allele detection.


:warning: Due to 
[legal restrictions](https://pubmlst.org/terms-conditions)
introduced by PubMLST in December 2024, I am
no longer permitted to distribute any version
of the PubMLST database with `mlst` 
after that date. 
Please use our 
[mlstdb](https://github.com/MDU-PHL/mlstdb)
tool to legally obtain the latest 
schemes and alleles.

<br clear="right">

## Quick Start

```
% mlst contigs.fa
contigs.fa  neisseria  11149  abcZ(672) adk(3) aroE(4) fumC(3) gdh(8) pdhC(4) pgm(6)

% mlst genome.gbk.gz
genome.gbk.gz  sepidermidis  184  arcC(16) aroE(1) gtr(2) mutS(1) pyrR(2) tpiA(1) yqiL(1)

% mlst --full new.fa
FILE    SCHEME       ST  STATUS  SCORE  ALLELES
new.fa  mgenitalium  -   NOVEL   90      MLST_adk(7);MLST_atpA(1);MLST_gmk(1);MLST_gyrB(1);MLST_pgm(3);MLST_ppa(1)

% mlst --label Anthrax GCF_001941925.1_ASM194192v1_genomic.fna.bz2
Anthrax  bcereus  -  glp(24) gmk(1) ilv(~83) pta(1) pur(~71) pyc(37) tpi(41)

% mlst --nopath /opt/data/refseq/S_pyogenes/*.fna
NC_018936.fna  spyogenes  28   gki(4)   gtr(3)   murI(4)   mutS(4)  recP(4)    xpt(2)   yqiL(4)
NC_017596.fna  spyogenes  11   gki(2)   gtr(6)   murI(1)   mutS(2)  recP(2)    xpt(2)   yqiL(2)
NC_008022.fna  spyogenes  55   gki(11)  gtr(9)   murI(1)   mutS(9)  recP(2)    xpt(3)   yqiL(4)
NC_006086.fna  spyogenes  382  gki(5)   gtr(52)  murI(5)   mutS(5)  recP(5)    xpt(4)   yqiL(3)
NC_008024.fna  spyogenes  -    gki(5)   gtr(11)  murI(8)   mutS(5)  recP(15?)  xpt(2)   yqiL(1)
NC_017040.fna  spyogenes  172  gki(56)  gtr(24)  murI(39)  mutS(7)  recP(30)   xpt(2)   yqiL(33)

% mlst --full --fofn files.txt --csv --outfile mlst.csv
# data saved in 'mlst.csv'
```

## Installation

### Conda
If you are using [Conda](https://bioconda.github.io/user/install.html)
```
% conda install -c conda-forge -c bioconda  mlst
```

### Source

```
% cd $HOME
% git clone https://github.com/tseemann/mlst.git
% $HOME/mlst/bin/mlst --help
```   
## Usage

Simply just give it a genome file in FASTA/GenBank/EMBL/FASTQ format,
optionally compressed with gzip, zip or bzip2.

```
% mlst contigs.fa
contigs.fa  neisseria  11149  abcZ(672) adk(3) aroE(4) fumC(3) gdh(8) pdhC(4) pgm(6)
```

It returns a tab-separated line containing
* the filename
* the matching PubMLST scheme name
* the ST (sequence type)
* the allele IDs

You can give it multiple files at once, and they can be in
FASTA/GenBank/EMBL/FASTQ format, and even compressed with gzip, bzip2 or zip.

For FASTQ reads (Illumina or ONT), `mlst` uses `kma` to extract consensus
allele sequences before running the standard BLAST typing pipeline (run
`mlst --setupdb` first to build the KMA index). Paired-end R2 files are
auto-detected and consolidated when present (disable with `--no-pair`), ONT
long reads are auto-detected by read length, and minimum consensus depth can
be adjusted with `--mindepth` (default `3`).

```
% mlst genomes/*
genomes/6008.fna        saureus         239  arcc(2)   aroe(3)   glpf(1)   gmk_(1)   pta_(4)   tpi_(4)   yqil(3)
genomes/strep.fasta.gz  ssuis             1  aroA(1)   cpn60(1)  dpr(1)    gki(1)    mutS(1)   recA(1)   thrA(1)
genomes/NC_002973.gbk   lmonocytogenes    1  abcZ(3)   bglA(1)   cat(1)    dapE(1)   dat(3)    ldh(1)    lhkA(3)
genomes/L550.gbk.bz2    leptospira      152  glmU(26)  pntA(30)  sucA(28)  tpiA(35)  pfkB(39)  mreA(29)  caiB(29)
```

### Without auto-detection

You can force a particular scheme (useful for reporting systems):

```
% mlst --scheme neisseria NM*
NM003.fa   neisseria  4821  abcZ(222)  adk(3)  aroE(58)  fumC(275)  gdh(30)  pdhC(5)  pgm(255)
NM005.gbk  neisseria  177   abcZ(7)    adk(8)  aroE(10)  fumC(38)   gdh(10)  pdhC(1)  pgm(20)
NM011.fa   neisseria  11    abcZ(2)    adk(3)  aroE(4)   fumC(3)    gdh(8)   pdhC(4)  pgm(6)
NMC.gbk.gz neisseria  8     abcZ(2)    adk(3)  aroE(7)   fumC(2)    gdh(8)   pdhC(5)  pgm(2)
```

You can make `mlst` behave like older version before auto-detection existed
by  providing the `--legacy` parameter with the  `--scheme` parameter. In that case
it will print a fixed tabular output with a heading containing allele names specific to that scheme:

```
% mlst --legacy --scheme neisseria *.fa
FILE      SCHEME     ST    abcZ  adk  aroE  fumC  gdh  pdhC  pgm
NM003.fa  neisseria  11    2     3    4     3       8     4    6
NM009.fa  neisseria  11149 672   3    4     3       8     4    6
MN043.fa  neisseria  11    2     3    4     3       8     4    6
NM051.fa  neisseria  11    2     3    4     3       8     4    6
NM099.fa  neisseria  1287  2     3    4    17       8     4    6
NM110.fa  neisseria  11    2     3    4     3       8     4    6
```

### Available schemes

To see which MLST schemes are supported:

```
% mlst --info | csvtk -t pretty

SCHEME           LOCI    TYPES   ALLELES   DATE         LOCI_NAMES
--------------   -----   -----   -------   ----------   --------------------------------------------------
mbovis           7       193     154       2025-06-25   adh1 gltX gpsA gyrB pta2 tdk tkt
mhominis_3       11      43      190       2023-11-05   eST uvrA gyrB ftsY tuf gap p120' vaa lmp1 lmp3 p60
mhyopneumoniae   3       255     254       2025-12-14   adk rpoB tpiA
mcanis           7       83      153       2019-10-21   ack cpn60 fdh pta purA sar tuf
mhyorhinis       6       265     148       2025-08-20   dnaA rpoB gyrB gltX adk gmk
mgallisepticum   7       119     249       2025-12-05   atpG dppC DUF3196 lgT mraW plsC ugpA
mflocculare      3       8       22        2018-07-03   adk rpoB tpiA
...
```
This output is TSV by default but will 
honour the `--csv` option.
The older `--list` and `--longlist` are still
available for backward compatibility.

### Missing data

`mlst` does not just look for exact matches to full length alleles. 
It attempts to tell you as much as possible about what it found using the
notation below:

| Symbol | Meaning | Length | Identity |
| :---   | :---    | :---   | :--- |
| `n`    | exact intact allele                   | 100%            | 100% |
| `~n`   | novel full length allele similar to n | 100%            | &ge; `--minid` |
| `n?`   | partial match to known allele         | &ge; `--mincov` | &ge; `--minid` |
| `-`    | allele missing                        | &lt; `--mincov` | &lt; `--minid` |
| `n,m`  | multiple alleles                      | &nbsp;          | &nbsp; |

### Scoring system

Each MLST prediction gets a score out of 100.
The score for a scheme with N alleles is as follows:

| Points | For | Example |
| :----- | :-- | :-----  |
| +90/N  | exact allele match | `42` |
| +63/N  | novel allele match (70% of an exact allele) |`~42` |
| +45/N  | partial allele match (50% of an exact allele) | `42?`|
| 0      | missing allele  | `-` |
| +10    | a matching ST type for the allele combination | `248` |

It is possible to filter results using the `--minscore` option which takes a
value between 1 and 100. If you only want to report known ST types, then use
`--minscore 100`. To also include novel combinations of existing alleles with
no ST type, use `--minscore 90`. The default is `--minscore 50` which is an
_ad hoc_ value I have found allows for genuine partial ST matches
but eliminates false positives.

### Tied schemes

When auto-detecting a scheme, a genome can occasionally match two or more
schemes with the exact same top score (for example, closely related species or
overlapping schemes in PubMLST that both score `100`).

Whenever a tie occurs, `mlst` emits a `WARNING:` to `stderr` listing the tied
schemes and their score, e.g.:

```
WARNING: cronobacter(428)==ecloacae(528) score=100 genome.fna
```

By default, `mlst` still outputs a single row per input file and breaks ties
deterministically by:

1. Highest score
2. Largest number of loci in the scheme
3. Scheme name (alphabetically)

If you want to see **all** equally scoring top schemes in the output (rather
than only the first deterministic winner), pass the `--ties` option:

```
% mlst --full --ties genome.fna
```

With `--ties`, `mlst` prints one row per tied top scheme (and includes all tied
matches in `--json` output) while still emitting the `WARNING:` on `stderr`.
Note that this can produce more than one output row per input file. If you
already know the species, consider using `--scheme <name>` to force the
expected scheme.

## Output formats

There are 3 output formats. 
I recommend using `--full` mode.
By default they are TSV, 
but CSV can be enabled with `--csv`.

### Default

This format does not have any column headings.

| Column  | Description   | Example |
| :------ | :----------   | :------ |
| 1       | Filename      | `genome.gbk` |
| 2       | Scheme        | `mgenitalium` |
| 3       | Sequence Type | `148` |
| 4       | Allele 1      | `adk(7)` |
| 5       | Allele 2      | `atpA(1)` |
| 6 +     | Allele 3 ...  | ... |

### Full `--full` (recommended)

This preferred format has 7 columns:

| Column  | Description | Example |
| :-----  | :---------- | :------ |
| FILE    | Input filename | `genome.gbk` |
| SCHEME  | Auto-detected scheme | `mgenitalium` |
| ST      | Sequence Type assigned | `148` |
| STATUS  | Quality of genotype | `NOVEL` (read [more](#status)) |
| SCORE   | Score of genotype | `90` |
| ALLELES | Identified alleles | `adk(7);atpA(1);gmk(1);gyrB(1);pgm(3);ppa(1)` |
| META    | Extra scheme metadata (`name=value;...` or `-`) | `clonal_complex=CC17` |

#### Status

These codes are in development.
Some of them are stable, but others 
are subject to change.

| STATUS  | Meaning | Stable? |
| :-----  | :------ | :------ |
| PERFECT | Exact matches to a known ST | YES |
| NOVEL   | Exact matches, but no ST yet | YES |
| NONE    | No allele matches whatsoever | YES |
| MIXED   | Has at least one mixed allele | YES
| MISSING | Has at least one missing allele | no |
| BAD     | If none of the above & score below 70 | no |
| OK      | If none of the above | no |

### Legacy `--legacy`

This format has a variable number of columns
per line, depending on how many alleles are
in the scheme found. This makes it hard to 
use for mixtures of species, so you should use
`--full` for that mode.

| Column   | Description      | Example |
| :-----   | :----------      | :------ |
| FILE     | Input filename   | `genome.gbk` |
| SCHEME   | From `--scheme`  | `mgenitalium` |
| ST       | Sequence Type    | `148` |
| ALLELE_1 | Allele 1 number  | `7` |
| ALLELE_2 | Allele 2 number  | `1` |
| ALLELE_n | Allele number    | _integer_ |

## Tweaking the output

The output is TSV (tab-separated values). This makes it easy to parse 
and manipulate with Unix utilities like cut and sort etc. For example, 
if you only want the filename and ST you can do the following:
```
% mlst --scheme abaumannii AB*.fasta | cut -f1,3 > ST.tsv
```    
If you prefer CSV because it loads more smoothly into MS Excel, use the `--csv` option:
```
% mlst --csv Peptobismol.fna.gz > mlst.csv
```
JSON output is available too; it returns an array of dictionaries, one per
input file. The `id` will be the same as `filename` unless `--label` is
used, but that only works when scanning a single file.
```
% mlst -q --json out.json test/example.gbk.gz test/novel.fasta.bz2
% cat out.json
[
   {
      "scheme" : "sepidermidis",
      "alleles" : {
         "mutS" : "1",
         "yqiL" : "1",
         "tpiA" : "1",
         "pyrR" : "2",
         "gtr" : "2",
         "aroE" : "1",
         "arcC" : "16"
      },
      "sequence_type" : "184",
      "filename" : "test/example.gbk.gz",
      "id" : "test/example.gbk.gz"
   },
   {
      "sequence_type" : "-",
      "filename" : "test/novel.fasta.bz2",
      "scheme" : "spneumoniae",
      "alleles" : {
         "gki" : "2",
         "aroE" : "7",
         "ddl" : "22",
         "gdh" : "15",
         "xpt" : "1",
         "recP" : "~10",
         "spi" : "6"
      },
      "id" : "test/novel.fasta.bz2"
   }
]
```
You can also save the "novel" alleles for submission to PubMLST:
```
% mlst -q --novel nouveau.fa s_myces.fasta

% cat nouveau.fa

>streptomyces.recA-e562a2cd93e701e3b58ba0670bcbba0c s_myces.fasta
GACGTGGCCCTCGGCGTCGGCGGTCTGCCGCGCGGCCGCGTCGTCGAGATCTACGGACCGGAGTCCTCC...
```
The format of the sequence IDs is `scheme.allele-hash filename` where
`hash` is the hexadecimal MD5 digest of the allele DNA sequence.

## Mapping to genus/species

Included is a file called `db/scheme_species_map.tab` which has 3
tab-separated columns as follows:

```
#SCHEME GENUS   SPECIES
abaumannii      Acinetobacter   baumannii
abaumannii_2    Acinetobacter   baumannii
achromobacter   Achromobacter
aeromonas       Aeromonas
afumigatus      Aspergillus     afumigatus
arcobacter      Arcobacter
bburgdorferi    Borrelia        burgdorferi
bhampsonii      Brachyspira     hampsonii
bhenselae       Bartonella      henselae
borrelia        Borrelia
bpilosicoli     Brachyspira     pilosicoli
<snip>
```

Note that some schemes are species specific, and others are genus
specific, so the `SPECIES` column is empty.  Note that the same
species/genus can apply to multiple schemes, see `abaumannii` above.

## Updating the bundled database

The `mlst` software no longer provides a script
to update the database. This is because PubMLST
now requires a user account and a private key
to access data through the
[PubMLST API](https://pubmlst.org/api).
You can use the
[mlstdb](https://github.com/MDU-PHL/mlstdb)
tool to help you do this.

If you do download a new database, make
sure it's in `/path/to/mlst/db/pubmlst`
and run `mlst --setupdb` before
attempting to run `mlst`.

If you want `mlst` to use a different bundled database
location by default, set `MLST_DBDIR` to the directory
containing the `blast` and `pubmlst` folders. This changes
the default `--blastdb` path to `MLST_DBDIR/blast/mlst.fa`
and the default `--datadir` path to `MLST_DBDIR/pubmlst`. Explicit `--blastdb`
and `--datadir` options still override these defaults.

## Adding a scheme 

If you want to add a custom private scheme
with `mlst` you can

### The directory structure

Each MLST scheme exists in a folder within the `mlst/db/pubmlst` folder.
The name of the folder is the scheme name, say `saureus` for 
*Staphylococcus aureus*. It contains files like this:
```
% cd mlst/db/pubmlst/saureus
% ls -1
saureus.txt
arcC.tfa
aroE.tfa
glpF.tfa
gmk.tfa
pta.tfa
tpi.tfa
yqiL.tfa
```
The folder name (ie. `saureus`) **must** be the same name
as the scheme file (ie. `saureus.txt`) or it will not work.

### The scheme file

The `saureus.txt` is a tab-separated file containing one ST definition
per row. The header line must be present.  Extra metadata columns with names
`mlst_clade,clonal_complex,species,CC,Lineage,MLST_cluster` are not treated as
loci (and are reported in the `META` column of `--full` and `meta` in `--json`).

```
% head -n 5 saureus.txt
ST      arcC    aroE    glpF    gmk     pta     tpi     yqiL    clonal_complex
1       1       1       1       1       1       1       1
2       2       2       2       2       2       2       26
3       1       1       1       9       1       1       12
4       10      10      8       6       10      3       2
```

### The allele sequence files

Each of the `.tfa` files are nucleotide FASTA files with the allele
sequences for each locus. There must be a `.tfa` file for each and every
allele locus in the TSV scheme `.txt` file. Here is what the `arcC.tfa`
file looks like:
```
% head -n 20 arcC.tfa
>arcC_1
TTATTAATCCAACAAGCTAAATCGAACAGTGACACAACGCCGGCAATGCCATTGGATACT
TGTGGTGCAATGTCACAGGGTATGATAGGCTATTGGTTGGAAACTGAAATCAATCGCATT
TTAACTGAAATGAATAGTGATAGAACTGTAGGCACAATCGTTACACGTGTGGAAGTAGAT
AAAGATGATCCACGATTCAATAACCCAACCAAACCAATTGGTCCTTTTTATACGAAAGAA
GAAGTTGAAGAATTACAAAAAGAACAGCCAGACTCAGTCTTTAAAGAAGATGCAGGACGT
GGTTATAGAAAAGTAGTTGCGTCACCACTACCTCAATCTATACTAGAACACCAGTTAATT
CGAACTTTAGCAGACGGTAAAAATATTGTCATTGCATGCGGTGGTGGCGGTATTCCAGTT
ATAAAAAAAGAAAATACCTATGAAGGTGTTGAAGCG
>arcC_2
TTATTAATCCAACAAGCTAAATCGAACAGTGACACAACGCCGGCAATGCCATTGGATACT
TGTGGTGCAATGTCACAAGGTATGATAGGCTATTGGTTGGAAACTGAAATCAATCGCATT
TTAACTGAAATGAATAGTGATAGAACTGTAGGCACAATCGTAACACGTGTGGAAGTAGAT
AAAGATGATCCACGATTTGATAACCCAACTAAACCAATTGGTCCTTTTTATACGAAAGAA
GAAGTTGAAGAATTACAAAAAGAACAGCCAGGCTCAGTCTTTAAAGAAGATGCAGGACGT
GGTTATAGAAAAGTAGTTGCGTCACCACTACCTCAATCTATACTAGAACACCAGTTAATT
CGAACTTTAGCAGACGGTAAAAATATTGTCATTGCATGCGGTGGTGGCGGTATTCCAGTT
ATAAAAAAAGAAAATACCTATGAAGGTGTTGAAGCG
```

The FASTA sequence IDs must be named as `>allele_number` or
`>allele-number`. Ideally the sequences will not contain any
ambiguous IUPAC symbols. *i.e.* just `A,T,C,G`.

### Adding a new scheme

1. Make a new folder in `mlst/db/pubmlst/SCHEME`
2. Put your `SCHEME.txt` file in there
3. Put your `ALLELE.tfa` files in there
4. Run `mlst --setupdb` to update the BLAST and KMA indices
5. Run `mlst --info | grep SCHEME` to see if it exists
6. Run `mlst --scheme SCHEME file.fasta` to see if it works

If it doesn't - go back and check you really did do Step 4 above.

## Citations

The `mlst` software incorporates components of the 
[PubMLST database](https://pubmlst.org/policy.shtml)
which must be cited in any publications that use `mlst`:

*"This publication made use of the PubMLST website (https://pubmlst.org/)
developed by Keith Jolley 
[Wellcome Open Res. 2018 Sep 24:3:124](https://pubmed.ncbi.nlm.nih.gov/30345391/)
and sited at the University of Oxford.  The development of that website was
funded by the Wellcome Trust".*

You should also cite this software (currently unpublished) as:

* Seemann T, `mlst` **Github** https://github.com/tseemann/mlst

## Feedback

Please submit via the [Github Issues page](https://github.com/tseemann/mlst/issues)

## Licence

[GPL v2](https://raw.githubusercontent.com/tseemann/mlst/master/LICENSE)

## Author

* [Torsten Seemann](https://tseemann.github.io/)
