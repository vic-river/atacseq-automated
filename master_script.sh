#!/bin/bash

#TEST="/home/users/d/deriver2/ATACseq/test_fastq"
RAW="/home/users/d/deriver2/ATACseq/raw_fastq"

TRIM="/home/users/d/deriver2/ATACseq/trimmed_fastq"
BAM="/home/users/d/deriver2/ATACseq/bam"
MARKED="/home/users/d/deriver2/ATACseq/marked_bam"
FILTERED="/home/users/d/deriver2/ATACseq/filtered_bam"
BIGWIG="/home/users/d/deriver2/ATACseq/bigwig"
PEAKS="/home/users/d/deriver2/ATACseq/peaks"

mkdir -p "$TRIM" "$BAM" "$MARKED" "$FILTERED" "$BIGWIG" "$PEAKS"

JID_LIST=""

#REPLACE WITH $RAW ONCE TESTS FOR TROUBLESHOOTING ARE DONE
for file in "$RAW"/*_R1_001.fastq.gz; do
    base=$(basename "$file" _R1_001.fastq.gz)

    echo "Submitting Pipeline for : $base"

## Submit Cutadapt job for this file and capture its job ID (1)
     JOB_CUT=$(sbatch --parsable \
        --export=file="$file",OUTPUT_FOLDER="$TRIM" \
        -e "$TRIM/${base}.cutadapt.err" \
        cutadapt_slave.sh)

## Submit Bowtie job dependent on Cutadapt and capture its job ID (2)
    JOB_BOW=$(sbatch --parsable \
	--dependency=afterok:$JOB_CUT \
        --export=file="$TRIM/${base}_trimmed_R1_001.fastq.gz",OUTPUT_FOLDER="$BAM" \
        -e "$BAM/${base}.bowtie.err" \
        bowtie_slave.sh)

## Submit Mark job dependent on Bowtie and capture its job ID (3)
    JOB_MARK=$(sbatch --parsable \
	--dependency=afterok:$JOB_BOW \
        --export=file="$BAM/${base}.Aligned.sortedByCoord.bam",OUTPUT_FOLDER="$MARKED" \
        -e "$MARKED/${base}.mark.err" \
        mark_slave.sh)

## Submit Filter job dependent on Mark and capture its job ID (4)
    JOB_FILTER=$(sbatch --parsable \
	--dependency=afterok:$JOB_MARK \
        --export=file="$MARKED/${base}.sortedByCoord.Picard.bam",OUTPUT_FOLDER="$FILTERED" \
	-e "$FILTERED/${base}.filter.err" \
        filter_slave.sh)

## Submit Bigwig job dependent on Filter and capture its job ID (5)
    JOB_BIGWIG=$(sbatch --parsable \
        --dependency=afterok:$JOB_FILTER \
        --export=file="$FILTERED/${base}.QualTrim_NoDup_NochrM_SortedByCoord.bam",OUTPUT_FOLDER="$BIGWIG" \
        -e "$BIGWIG/${base}.bigwig.err" \
        bigwig_slave.sh)

## Submit PeakCalling job dependent on Filter and capture its job ID (5)
    JOB_PEAK=$(sbatch --parsable \
        --dependency=afterok:$JOB_FILTER \
        --export=file="$FILTERED/${base}.QualTrim_NoDup_NochrM_SortedByCoord.bam",OUTPUT_FOLDER="$PEAKS" \
        -e "$PEAKS/${base}.peaks.err" \
        macs2_slave.sh)

## Submit each Peak result to JID_LIST
    JID_LIST="${JID_LIST}:${JOB_PEAK}"
done

JOB_CONSENSUS=$(sbatch --parsable \
	--dependency=afterok$JID_LIST \
	consensus_slave.sh)

echo "Submitted Consensus Job (Job ID: $JOB_CONSENSUS) - Waiting for slaves..."

sbatch --dependency=afterok:$JOB_CONSENSUS counts_slave.sh

echo "Submitted Counting Job - Waiting for Consensus..."
echo "Pipeline fully launched. You can go take a coffee break."




