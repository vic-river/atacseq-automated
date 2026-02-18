#!/bin/bash

#SBATCH --time=12:00:00 
#SBATCH --cpus-per-task=8 
#SBATCH --mem=40G
#SBATCH --partition=shared-cpu

set -e
set -o pipefail

##load modules
ml GCC/10.3.0 SAMtools/1.12

base=$(basename "$file" .sortedByCoord.Picard.bam)

echo "Starting Filter for $base" >&2

##filter BAM file, remove reads mapping to mitochondrial DNA, and index the result
samtools view -h -F 1796 -q 20 -@ 4 "${file}" | \
grep -v 'chrM' | \
samtools view -b -o "${OUTPUT_FOLDER}/${base}.QualTrim_NoDup_NochrM_SortedByCoord.bam" -@ 4 && \
samtools index "${OUTPUT_FOLDER}/${base}.QualTrim_NoDup_NochrM_SortedByCoord.bam" -@ 4

echo "Reads before filtering:" >&2
samtools view -c "${file}"

echo "Reads after filtering:" >&2
samtools view -h -F 1796 -q 20 ${file} \
    | grep -v 'chrM' \
    | samtools view -c

echo "Filter Job Finished Successfully" >&2

#### Duplicates are eliminated here: marked in Picard.






