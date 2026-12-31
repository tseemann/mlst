#!/usr/bin/env bats

setup() {
  name="mlst"
  bats_require_minimum_version 1.5.0
  dir=$(dirname "$BATS_TEST_FILENAME")
  cd "$dir"
  bin="$dir/../bin/$name"
  exe="$bin --quiet --skipcheck"
  tab=$'\t'
  SEPI="${tab}sepidermidis${tab}184${tab}"
}

@test "Script syntax check" {
  run -0 perl -c "$dir/../bin/$name"
}
@test "Version" {
  run -0 $exe --version
  [[ "$output" =~ "$name" ]]
}
@test "Help" {
  run -0 $exe --help
  [[ "$output" =~ "threads" ]]
}
@test "Try --check" {
  run -0 $bin --check
  [[ "$output" =~ "OK" ]]
}
@test "No parameters" {
  run $exe
}
@test "Bad option" {
  run ! $exe --doesnotexist
  [[ "$output" =~ "Unknown option" ]]
  [[ ! "$output" =~ "USAGE" ]]
}
@test "List schemes --list" {
  run -0 $exe --list
  [[ "$output" =~ "saureus" ]]
}
@test "List schemes with MLST_DBDIR" {
  run -0 env MLST_DBDIR="$dir/../db" $exe --list
  [[ "$output" =~ "saureus" ]]
}
@test "Non-existent MLST_DBDIR" {
  run ! env MLST_DBDIR=/nonexistent_mlst_dbdir $exe
  [[ "$output" =~ "Database directory does not exist" ]]
}
@test "Explicit --datadir overrides non-existent MLST_DBDIR" {
  run -0 env MLST_DBDIR=/nonexistent_mlst_dbdir $exe --datadir "$dir/../db/pubmlst" --list
  [[ "$output" =~ "saureus" ]]
}
@test "List schemes --longlist" {
  run -0 $exe --longlist
  [[ "$output" =~ "saureus" ]]
}
@test "List schemes --info" {
  local expected_date
  expected_date=$(perl -n -e 'print $1 if /"last_updated"\s*:\s*"(\d{4}-\d{2}-\d{2})"/' "$dir/../db/pubmlst/efaecium/efaecium_info.json")
  [[ -n "$expected_date" ]]
  run -0 $exe --info
  [[ "${lines[0]}" =~ "LOCI" ]]
  [[ "$output" =~ "saureus" ]]
  [[ "$output" =~ efaecium${tab}.*${tab}${expected_date}${tab} ]]
  [[ "$output" =~ aphagocytophilum${tab}7${tab} ]]
  [[ ! "$output" =~ mgenitalium${tab}6${tab}0${tab}0${tab} ]]
}
@test "Passing a folder" {
  run ! $exe $dir
  [[ "$output" =~ "directory" ]]
}
@test "Null input" {
  run ! $exe null.fa
  [[ "$output" =~ "ERROR" ]]
}
@test "Empty input" {
  run ! $exe --no-quiet empty.fa
  [[ "$output" =~ "Sequence contains no data" ]]
}
@test "Plain FASTA" {
  run -0 $exe example.fna
  [[ "$output" =~ "$SEPI" ]]  
}
@test "Gzipped FASTA" {
  run -0 $exe example.fna.gz
  [[ "$output" =~ "$SEPI" ]]  
}
@test "Gzipped Genbank" {
  run -0 $exe example.gbk.gz
  [[ "$output" =~ "$SEPI" ]]  
}
@test "Bzipped FASTA" {
  run -0 $exe novel.fasta.bz2
  [[ "$output" =~ "leptospira_2" ]]  
}
@test "Zipped FASTA" {
  run -0 $exe mixed.fa.zip
  [[ "$output" =~ "mgen" ]]
}
@test "FOFN input" {
  run -0 $exe --quiet --fofn fofn.txt
  [[ "${lines[0]}" =~ $SEPI ]]  
  [[ "${lines[1]}" =~ $SEPI ]]  
  [[ "${lines[2]}" =~ $SEPI ]]  
}
@test "Bad FOFN input" {
  run ! $exe --fofn /dev/null
}
@test "Missing FOFN file" {
  run ! $exe --fofn /nonexistent_fofn.txt
  [[ "$output" =~ "Unable to read --fofn" ]]
}
@test "FOFN with blank lines and CRLF" {
  local fofn="${BATS_TMPDIR}/fofn_crlf.txt"
  printf "example.fna\r\n\r\n  example.fna.gz  \r\n\n" > "$fofn"
  run -0 $exe --quiet --fofn "$fofn"
  [[ "${#lines[@]}" -eq 2 ]]
  [[ "${lines[0]}" =~ $SEPI ]]
  [[ "${lines[1]}" =~ $SEPI ]]
}
@test "Try --skipcheck" {
  run -0 $exe --no-quiet --skipcheck example.fna.gz
  [[ ! "$output" =~ "Checking mlst dependencies" ]]
}
@test "Accept STDIN" {
  run bats_pipe gzip -d -c example.fna.gz \| $exe /dev/stdin
  [[ "$output" =~ $SEPI ]]  
}
@test "Check --debug works" {
  run -0 $exe --debug example.fna.gz
  [[ "$output" =~ "=== DEBUG" ]]  
}
@test "Two files in legacy mode " {
  run -0 $exe example.fna.gz example.gbk.gz
  [[ "$output" =~ $SEPI ]]  
}
@test "Finds duplicate alleles" {
  run -0 $bin mixed.fa.zip
  [[ "$output" =~ "pgm(3,3)"  ]]
  [[ "$output" =~ "atpA(1,1)" ]]
  [[ "$output" =~ "WARNING"  ]]
}

@test "Decimal allele IDs are reported" {
   run -0 perl -e '$line = "ngstar.penA_2.002\t884\t884\t884\tq1\t1\t884\tACGT\tplus"; $line =~ m/^ (\w+)\.([^\t]+?)[_-](\d+(?:\.\d+)?) \t (\d+) \t (\d+) \t (\d+) \t (\S+) \t (\d+) \t (\d+) \t (\S+) \t (\S+) $/x or exit 1; print "$1 $2 $3"'
   [[ "$output" == "ngstar penA 2.002" ]]
}
@test "Locus names with hyphens and apostrophes match" {
   run -0 perl -e '
     for my $case (["halobacteria.EF-2_1", "halobacteria EF-2 1"], ["halobacteria.rpoB\x27_1", "halobacteria rpoB\x27 1"], ["mhominis_3.p120\x27_1", "mhominis_3 p120\x27 1"]) {
       my $line = "$case->[0]\t500\t500\t500\tq1\t1\t500\tACGT\tplus";
       $line =~ m/^ (\w+)\.([^\t]+?)[_-](\d+(?:\.\d+)?) \t (\d+) \t (\d+) \t (\d+) \t (\S+) \t (\d+) \t (\d+) \t (\S+) \t (\S+) $/x or die "failed: $case->[0]";
       "$1 $2 $3" eq $case->[1] or die "mismatch: $1 $2 $3 vs $case->[1]";
     }
   '
}

@test "Decimal duplicate alleles sort numerically" {
  run -0 perl -e '$as = "10.001,2.002,2.001"; if ($as =~ m/,/ and $as =~ m/^[\d.,]+$/) { $as = join ",", sort { $a <=> $b } split m/,/, $as; } print $as'
  [[ "$output" == "2.001,2.002,10.001" ]]
}
@test "Decimal exact alleles classify as NOVEL" {
  run -0 perl -e 'my @code = ("1", "2.002", "3"); print((!grep { !m/^\d+(?:\.\d+)?$/ } @code) ? "NOVEL" : "OK")'
  [[ "$output" == "NOVEL" ]]
}
@test "CSV output" {
  run -0 $exe --csv mixed.fa.zip
  [[ "${lines[0]}" =~ ",\"MLST_gyrB(1,1)\"," ]]  
}
@test "Detect PERFECT" {
  run -0 $exe --full --csv example.fna
  [[ "${lines[1]}" =~ ",PERFECT," ]]
}
@test "Detect MIXED" {
  run -0 $exe --full --csv mixed.fa.zip
  [[ "${lines[1]}" =~ ",MIXED," ]]
}
@test "Detect NOVEL" {
  run -0 $exe --full --csv novel.fa
  [[ "${lines[1]}" =~ ",NOVEL," ]]
}
@test "Detect MISSING" {
  run -0 $exe --full --csv messy.fa
  [[ "${lines[1]}" =~ ",MISSING," ]]
}
@test "Detect NONE" {
  run -0 $exe --full --csv none.fa
  [[ "${lines[1]}" =~ ",NONE," ]]
}

@test "JSON output" {
  local outfile="${BATS_TMPDIR}/$name.json"
  run -0 $exe --json "$outfile" example.fna.gz
  [[ -r "$outfile" ]]
  run -0 grep 'sequence_type' "$outfile"
  run -0 grep '"status"' "$outfile"
  run -0 grep '"score"' "$outfile"
  run -0 grep '"meta"' "$outfile"
}
@test "META column in --full output" {
  run -0 $exe --full example.fna
  [[ "${lines[0]}" =~ ${tab}META$ ]]
  [[ "${lines[1]}" =~ ${tab}-$ ]]
}
@test "Scheme metadata_of extracts clonal_complex and MLST_cluster" {
  run -0 perl -I"$dir/../perl5" -MMLST::Scheme -e '
    my $e = MLST::Scheme->new(dir => $ARGV[0], name => "efaecium");
    my $m1 = join(";", map { "$_->[0]=$_->[1]" } @{$e->metadata_of("1421")});
    my $a = MLST::Scheme->new(dir => $ARGV[0], name => "aphagocytophilum");
    my $m2 = join(";", map { "$_->[0]=$_->[1]" } @{$a->metadata_of("1")});
    print "$m1|$m2";
  ' "$dir/../db/pubmlst"
  [[ "$output" == "clonal_complex=CC17|clonal_complex=6;MLST_cluster=1" ]]
}
@test "Custom --max_target_seqs" {
  run -0 $exe --max_target_seqs 100000 example.fna
  [[ "$output" =~ "$SEPI" ]]
}
@test "Null allele pstS(0) in efaecium" {
  run -0 perl -I"$dir/../perl5" -MMLST::Scheme -e '
    my $s = MLST::Scheme->new(dir => "$ARGV[0]", name => "efaecium");
    my $sig = $s->signature_of({ atpA=>1, ddl=>1, gdh=>1, purK=>1, gyd=>1, adk=>1 });
    my $st = $s->sequence_type($sig);
    $sig =~ s{(?:^|/)\K-(?=/|$)}{0}g if $st ne "-";
    print "$st $sig";
  ' "$dir/../db/pubmlst"
  [[ "$output" == "1421 1/1/1/1/1/0/1" ]]
}
@test "Using --outfile" {
  local outfile="${BATS_TMPDIR}/$name.tsv"
  run -0 $exe --full --outfile "$outfile" messy.fa
  [[ "$output" == "" ]]
  [[ -r "$outfile" ]]
  run -0 wc -l < "$outfile"
  [[ ${lines[0]} == "2" ]]
}
@test "Custom label" {
  run -0 $exe --label GDAYMATE example.fna.gz
  [[ "$output" =~ "GDAYMATE" ]]
}
@test "Duplicate label" {
  run ! $exe --label double_trouble example.gbk.gz example.fna.gz
}
@test "Save novel allele " {
  local outfile="${BATS_TMPDIR}/$name.novel.fa"
  run -0 $exe --novel "$outfile" novel.fasta.bz2
  [[ -r "$outfile" ]]
  run -0 grep 'mreA' "$outfile"
}
@test "Test issue 146" {
  run -0 $exe issue146.fa
  [[ "$output" =~ "purE(25)" ]]  
}
@test "Script: show_seqs" {
  run -0 "$dir/../scripts/mlst-show_seqs" -s efaecium -t 111
  [[ "$output" =~ ">atpA_2" ]]  
}
@test "Equally good scheme warning" {
  run -0 $bin equality.fa.gz 
  [[ "$output" =~ "WARNING:" ]]  
}
@test "Deterministic tie-breaking across hash seeds" {
  run -0 env PERL_HASH_SEED=0x1 PERL_PERTURB_KEYS=1 $exe equality.fa.gz
  local out1="$output"
  run -0 env PERL_HASH_SEED=0x2 PERL_PERTURB_KEYS=1 $exe equality.fa.gz
  local out2="$output"
  run -0 env PERL_HASH_SEED=0x3 PERL_PERTURB_KEYS=1 $exe equality.fa.gz
  local out3="$output"
  [[ "$out1" == "$out2" ]]
  [[ "$out2" == "$out3" ]]
}
@test "Report all ties with --ties" {
  run -0 --separate-stderr $exe equality.fa.gz
  [[ "${#lines[@]}" -eq 1 ]]
  run -0 --separate-stderr $exe --ties equality.fa.gz
  [[ "${#lines[@]}" -ge 2 ]]
  [[ "$stderr" =~ "WARNING:" ]]
  run -0 --separate-stderr $exe --full --ties equality.fa.gz
  [[ "${#lines[@]}" -ge 3 ]]
  [[ "$stderr" =~ "WARNING:" ]]
}
@test "All schemes present in scheme_species_map.tab" {
  run -0 perl -e '
    my ($pubdir, $mapfile) = @ARGV;
    open my $fh, "<", $mapfile or die $!;
    my %mapped;
    while (<$fh>) {
      next if /^#/ || /^\s*$/;
      my ($s) = split /\t/;
      $mapped{$s} = 1;
    }
    opendir my $dh, $pubdir or die $!;
    my @missing = grep { !/^\./ && -d "$pubdir/$_" && !$mapped{$_} } readdir $dh;
    die "Missing schemes in $mapfile: @missing\n" if @missing;
  ' "$dir/../db/pubmlst" "$dir/../db/scheme_species_map.tab"
}
@test "Setup BLAST and KMA indexes with --setupdb" {
  local tmpdb="${BATS_TMPDIR}/mlst_setupdb"
  rm -rf "$tmpdb"
  mkdir -p "$tmpdb/pubmlst"
  cp -r "$dir/../db/pubmlst/sepidermidis" "$tmpdb/pubmlst/"
  run -0 $bin --setupdb --datadir "$tmpdb/pubmlst" --blastdb "$tmpdb/blast/mlst.fa"
  [[ ! -e "$tmpdb/blast/mlst.fa" ]]
  [[ -s "$tmpdb/blast/mlst.fa.nin" ]]
  [[ -s "$tmpdb/blast/mlst.comp.b" ]]
  [[ -s "$tmpdb/blast/mlst.seq.b" ]]
  [[ -s "$tmpdb/blast/mlst.name" ]]
  [[ -s "$tmpdb/blast/mlst.length.b" ]]
  run -0 $exe --datadir "$tmpdb/pubmlst" --blastdb "$tmpdb/blast/mlst.fa" example.fna
  [[ "$output" =~ "$SEPI" ]]
}
@test "FASTQ typing via KMA (Illumina paired, --no-pair, ONT)" {
  local tmpdb="${BATS_TMPDIR}/mlst_fastq_test"
  rm -rf "$tmpdb"
  mkdir -p "$tmpdb/pubmlst"
  cp -r "$dir/../db/pubmlst/sepidermidis" "$tmpdb/pubmlst/"
  run -0 $bin --quiet --setupdb --datadir "$tmpdb/pubmlst" --blastdb "$tmpdb/blast/mlst.fa"

  # Build tiny Illumina R1/R2 (150bp) and ONT (~800bp) FASTQ files from sepidermidis ST184 alleles
  perl -MIO::Compress::Gzip -e '
    my ($pubdir, $outdir) = @ARGV;
    my @alleles = (["arcC",16],["aroE",1],["gtr",2],["mutS",1],["pyrR",2],["tpiA",1],["yqiL",1]);
    my @seqs;
    for my $a (@alleles) {
      open my $fh, "<", "$pubdir/sepidermidis/$a->[0].tfa" or die $!;
      my ($keep, $buf) = (0, "");
      while (<$fh>) {
        if (/^>(\S+)/) { $keep = ($1 eq "$a->[0]_$a->[1]"); }
        elsif ($keep) { s/\s+//g; $buf .= $_; }
      }
      close $fh;
      push @seqs, $buf;
    }
    sub rc { my $s = reverse shift; $s =~ tr/ACGTacgt/TGCAtgca/; $s }
    my $z1 = IO::Compress::Gzip->new("$outdir/sample_R1.fastq.gz") or die $!;
    my $z2 = IO::Compress::Gzip->new("$outdir/sample_R2.fastq.gz") or die $!;
    my $zo = IO::Compress::Gzip->new("$outdir/ont.fastq.gz") or die $!;
    my ($id, $oid) = (0, 0);
    for my $s (@seqs) {
      my $pad = ("A" x 100) . $s . ("T" x 100);
      for (my $i = 0; $i <= length($pad) - 200; $i += 15) {
        my $frag = substr($pad, $i, 200);
        my $r1 = substr($frag, 0, 150);
        my $r2 = rc(substr($frag, -150));
        $id++;
        print $z1 "\@ill_${id}/1\n$r1\n+\n" . ("I" x length($r1)) . "\n";
        print $z2 "\@ill_${id}/2\n$r2\n+\n" . ("I" x length($r2)) . "\n";
      }
      my $lr = ("ACGT" x 50) . $s . ("TGCA" x 50);
      for my $rep (1..10) {
        $oid++;
        my $seq = ($rep % 2) ? $lr : rc($lr);
        print $zo "\@ont_${oid}\n$seq\n+\n" . ("I" x length($seq)) . "\n";
      }
    }
    $z1->close; $z2->close; $zo->close;
  ' "$tmpdb/pubmlst" "$tmpdb"

  # Auto-detect R2 from R1
  run -0 $exe --datadir "$tmpdb/pubmlst" --blastdb "$tmpdb/blast/mlst.fa" "$tmpdb/sample_R1.fastq.gz"
  [[ "${#lines[@]}" -eq 1 ]]
  [[ "$output" =~ "$SEPI" ]]

  # Consolidate when both R1 and R2 are passed
  run -0 $exe --datadir "$tmpdb/pubmlst" --blastdb "$tmpdb/blast/mlst.fa" "$tmpdb/sample_R1.fastq.gz" "$tmpdb/sample_R2.fastq.gz"
  [[ "${#lines[@]}" -eq 1 ]]
  [[ "$output" =~ "$SEPI" ]]

  # --no-pair disables R1/R2 consolidation
  run -0 $exe --no-pair --datadir "$tmpdb/pubmlst" --blastdb "$tmpdb/blast/mlst.fa" "$tmpdb/sample_R1.fastq.gz" "$tmpdb/sample_R2.fastq.gz"
  [[ "${#lines[@]}" -eq 2 ]]
  [[ "${lines[0]}" =~ "$SEPI" ]]
  [[ "${lines[1]}" =~ "$SEPI" ]]

  # ONT long reads auto-detected
  run -0 $exe --datadir "$tmpdb/pubmlst" --blastdb "$tmpdb/blast/mlst.fa" "$tmpdb/ont.fastq.gz"
  [[ "${#lines[@]}" -eq 1 ]]
  [[ "$output" =~ "$SEPI" ]]
}
