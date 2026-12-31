package MLST::Scheme;

use Moo;
use Path::Tiny;
use Data::Dumper;
use JSON qw(decode_json);
use MLST::Logger qw(err msg);

#.................................................................................

has dir => (is=>'ro', required=>1);
has name => (is=>'ro', required=>1);
has genes => (is=>'lazy');
has num_genes => (is=>'lazy');
has genotypes => (is=>'lazy');
has metadata => (is=>'lazy');
has num_genotypes => (is=>'lazy');
has num_alleles => (is=>'lazy');
has last_updated => (is=>'lazy');

sub _tab_file {
  my($self) = @_;
  sprintf "%s/%s/%s.txt", $self->dir, $self->name, $self->name;
}

sub _build_last_updated {
  my($self) = @_;
  my $NONE = "Unknown";
  my $jf = path($self->dir, $self->name, $self->name . '_info.json');
  if ($jf->is_file) {
    my $info = eval { decode_json($jf->slurp_raw) };
    if (ref($info) eq 'HASH' && defined $info->{last_updated}) {
      my $date = $info->{last_updated};
      return $date if $date =~ m/^\d{4}-\d{2}-\d{2}$/;
    }
  }
  my $df = path($self->dir, $self->name, 'database_version.txt');
  #print Dumper($df);
  return $NONE unless $df->is_file;
  my($date) = $df->lines({count=>1,chomp=>1});
  return $NONE if !defined($date) || $date eq '' || $date =~ m/[^\d-]/;
  return $date;
}

sub _build_num_genes {
  my($self) = @_;
  return scalar( @{ $self->genes } )
}

sub _build_genes {
  my($self) = @_;
  open my $fh, '<', $self->_tab_file()
    or err("Could not open scheme file: ".$self->_tab_file().": $!");
  my $header = <$fh>;
  $header =~ s/\r?\n$//;
  my @row = split m/\t/, $header;
  return [ grep { ! m/^(ST|mlst_clade|clonal_complex|species|CC|Lineage|MLST_cluster)$/ } @row ];
}

sub _build_genotypes {
  my($self) = @_;
  my $res = {};
  my @gene = @{ $self->genes };
  open my $fh, '<', $self->_tab_file()
    or err("Could not open scheme file: ".$self->_tab_file().": $!");
  while (<$fh>) {
    # Require trailing tab so only the header row is skipped, not custom ST IDs like "ST1"
    next if m/^ST\t/;
    s/\r?\n$//;
    my @col = split m/\t/;
    #allow
    #next unless $col[0] =~ m/^\d+$/;
    my $sig = join "/", map { $col[$_] || '-' } (1 .. @gene);
    $res->{ $sig } = $col[0];
  }  
  return $res;
}

sub _build_metadata {
  my($self) = @_;
  my $meta = {};
  open my $fh, '<', $self->_tab_file()
    or err("Could not open scheme file: ".$self->_tab_file().": $!");
  my $header = <$fh>;
  return $meta unless defined $header;
  $header =~ s/\r?\n$//;
  my @hdr = split m/\t/, $header;
  my @extra_idx = grep { $hdr[$_] =~ m/^(mlst_clade|clonal_complex|species|CC|Lineage|MLST_cluster)$/ } (1 .. $#hdr);
  return $meta unless @extra_idx;
  while (<$fh>) {
    # Require trailing tab so only the header row is skipped, not custom ST IDs like "ST1"
    next if m/^ST\t/;
    s/\r?\n$//;
    my @col = split m/\t/;
    my $st = $col[0];
    next unless defined $st && length $st;
    my @pairs;
    for my $i (@extra_idx) {
      my $val = $col[$i];
      if (defined $val && $val ne '') {
        push @pairs, [ $hdr[$i], $val ];
      }
    }
    $meta->{$st} = \@pairs if @pairs;
  }
  close $fh;
  return $meta;
}

sub _build_num_genotypes {
  my($self) = @_;
  my $g = $self->genotypes;
  #print Dumper($g);
  return scalar values %$g;
}

sub _build_num_alleles {
  my($self) = @_;
  my $count = 0;
  for my $gene ($self->genes->@*) {
    my $tfa = path($self->dir, $self->name, "$gene.tfa");
    next unless $tfa->is_file;
    open my $fh, '<', $tfa or next;
    while (<$fh>) {
      $count++ if m/^>/;
    }
    close $fh;
  }
  return $count;
}

sub sequence_type {
  my($self, $sig) = @_;
  return $self->genotypes->{ $sig } || '-';
}

sub metadata_of {
  my($self, $st) = @_;
  return [] if !defined($st) || $st eq '-';
  return $self->metadata->{$st} || [];
}

sub signature_of {
  my($self, $hash) = @_;
  my @sig;
  for my $gene ( @{ $self->genes } ) {
    push @sig, $hash->{$gene} || '-';
  }
  return join("/", @sig);
}

#.................................................................................

1;

