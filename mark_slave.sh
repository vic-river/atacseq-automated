#!/bin/bash

#SBATCH --time=12:00:00
#SBATCH --partition=shared-cpu
#SBATCH --mem=40G
#SBATCH --cpus-per-task=8

##safety
set -e
set -o pipefail

##load modules
ml GCC/10.3.0 SAMtools/1.12 Java/11.0.2


##basename for output
base=$(basename "$file" .Aligned.sortedByCoord.bam)

echo "Marking Duplicates for $base" >&2

##run Picard MarkDuplicates
java -Xmx30g -jar /opt/ebsofts/picard/2.21.1-Java-11/picard.jar MarkDuplicates \
    I="${file}" \
    O="${OUTPUT_FOLDER}/${base}.sortedByCoord.Picard.bam" \
    M="${OUTPUT_FOLDER}/${base}.metrix"

##index the BAM file using SAMtools
samtools index ${OUTPUT_FOLDER}/${base}.sortedByCoord.Picard.bam

echo "Marking Finished Successfully" >&2

#### MARK bam marks duplicates 
#### SAMtools indexing for information on where each chromosome is stored in the .bam file => for ICS analysis 









