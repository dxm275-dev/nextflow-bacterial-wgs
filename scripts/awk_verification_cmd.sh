#!/bin/sh
#awk_verification_cmd.sh
#awk command to run fastq check

awk '
NR % 4 == 2 {
    reads++
    bases += length($0)
}
END {
    print "Total reads:", reads
    print "Total bases:", bases
    print "Mean read length:", bases / reads
}' /home/dxm275/Bioinformatics/nextflow-bacterial-wgs/data/sample01.fastq
