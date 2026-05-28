package Koha::Plugin::Com::TestBug42704::TestBug42704;

use Modern::Perl;
use base qw(Koha::Plugins::Base);
use MARC::Record;


our $metadata = {
    name            => 'Test Bug 42704',
    author          => 'Pasi Kallinen',
    date_authored   => '2026-05-20',
    date_updated    => "2026-05-20",
    minimum_version => '25.05.00.000',
    maximum_version => undef,
    version         => '0.0.1',
    description     => 'TEST bug 42704: Additional contents record display plugin hook',
};

sub new {
    my ( $class, $args ) = @_;

    $args->{'metadata'} = $metadata;
    $args->{'metadata'}->{'class'} = $class;

    my $self = $class->SUPER::new($args);

    return $self;
}

sub install {
    my ( $self, $args ) = @_;

    return 1;
}

sub upgrade {
    my ( $self, $args ) = @_;

    return 1;
}

sub uninstall() {
    my ( $self, $args ) = @_;

    return 1;
}

# getrecordfield(record, "245a", "Title")
sub _getrecordfield {
    my ($record, $field, $text) = @_;

    return "ERROR:no record" if (ref($record) ne "MARC::Record");

    my $subfield = "a";
    my @data;

    if (length($field) == 4) {
        $subfield = substr($field, 3, 1);
        $field = substr($field, 0, 3);
    }

    return "ERROR: field length" if (length($field) != 3);

    return "ERROR: illegal field" if ($field !~ /^[0-9.]+$/);

    foreach my $f ($record->field($field)) {
        foreach my $sf ($f->subfield($subfield)) {
            push(@data, $sf);
        }
    }

    return "" if (scalar(@data) == 0);

    $field =~ s/\./x/g;

    my $s = "<span class=\"results_summary field_$field$subfield\">
      <span class=\"label\">$text: </span>".join("; ", @data)."</span>";

    return $s;
}

sub additional_content_record_display {
    my ( $self, $args ) = @_;

    my %ret = ( 'getrecordfield' => \&_getrecordfield,
        'foo' => "<b>BARBARBAR</b>" );
    return \%ret;
}

1;
