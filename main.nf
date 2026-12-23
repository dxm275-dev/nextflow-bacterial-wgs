#!/usr/bin/env nextflow
//Breaking Down Nextflow Pipeline Scripts

// Equivalent to the shell interpreter declaration in Bash.
nextflow.enable.dsl = 2

//These are the Pipeline parameters.  It functions like: 
// nextflow run main.nf --reads 'data/sample01.fastq'

params.reads = 'data/*.fastq'
params.outdir = 'results'

// This is where the process is defined.
// A process is defined as a reusable computational unit.

process COUNT_READS {

    tag "${reads.baseName}"

    publishDir params.outdir, mode: 'copy'

// This part allocates computational resources to the process

    cpus 1
    memory '512 MB'

// This part defines where inputs and outputs go.

    input:
    path reads

    output:
    path "${reads.baseName}.stats.tsv"

//Here is the actual shell commands
    script:
    """
# Is formatted to output a .tsv report and to detect empty or incomplete 4 line FASTQ records 
    
    awk '
    BEGIN {
    OFS = "\\t"
    print "metric", "value"
    }
    NR % 4 == 2 {

        # Count reads and total nucleotide bases
        count++

# The backslash sign is included to prevent Groovy from interpreting the AWK variable
        bases += length(\$0)

        # Create independent sequence copies
        seqG = \$0
        seqC = \$0

        # Count guanine bases
        gsub(/[^Gg]/, "", seqG)
        countG += length(seqG)

        # Count cytosine bases
        gsub(/[^Cc]/, "", seqC)
        countC += length(seqC)
    }

    END {
        if (count == 0 || bases == 0 || NR % 4 != 0)
            exit 1

        # Calculate final GC statistics
        total_GC = countC + countG
        GC_percentage = (total_GC / bases) * 100

        print "total_reads:", count
        print "total_bases:", bases
        print "mean_read_length:", bases / count
        print "total_g_bases:", countG + 0
        print "total_c_bases:", countC + 0
        print "total_gc:", total_GC
        print "gc_percentage:", GC_percentage
    }' "${reads}" > "${reads.baseName}.stats.tsv"
    """
}


// Below is where the data is connected to computational processes

workflow {

// Create an input channel containing FASTQ files
    reads_ch = Channel.fromPath(
        params.reads,
        checkIfExists: true
    )
// Pass the input channel to the COUNT_READS process
    COUNT_READS(reads_ch)

// Display the output file paths in the terminal
    COUNT_READS.out.view()
}

