#!/bin/bash

#SBATCH --time=12:00:00
#SBATCH --partition=shared-cpu
#SBATCH --mem=40G
#SBATCH --cpus-per-task=8

##safety
set -e
set -o pipefail

##load modules
module purge
ml GCC/10.3.0
ml Bowtie2/2.4.4
ml SAMtools/1.12

### (old code : ml GCC/10.3.0 SAMtools/1.12 (Bowtie2/2.4.4 : added) )

##DEBUG : Print what we received from master script : 

echo "DEBUG START" >&2
echo "DEBUG: input variable \$file is: '$file'" >&2
echo "DEBUG: the output folder is: '$OUTPUT_FOLDER'" >&2

if [ -z "$file" ]; then
	echo "ERROR: the variable \$file is empty! Master script did not pass it correctly." >&2
	exit 1
fi 

##Reconstruct paired end files from basename "$file"
R1="$file"
R2="${file/_R1_001/_R2_001}"

echo "DEBUG: R1 path: $R1" >&2
echo "DEBUG: R2 path: $R2" >&2
echo "DEBUG END" >&2
echo "-----------------------------------" >&2



##basename for output 
base=$(basename "$file" _trimmed_R1_001.fastq.gz)

echo "Starting Alignment for $base" >&2

#run Bowtie2 for alignment and pipe output to SAMtools for BAM conversion

### (old code : /srv/beegfs/scratch/shares/brauns_lab/Tools/bowtie2-2.4.4/bowtie2 \ )

bowtie2 \
	-p 8 \
	--maxins 2000 \
	-N 1 \
	-x /home/users/d/deriver2/ATACseq/indexes/mm10/mm10 \
	-1 "$R1" -2 "$R2" | \
	samtools view -b -h -o "$OUTPUT_FOLDER/${base}.raw.bam"

##sort bam
samtools sort -@ 8 -m 4G -O BAM \
	-o "$OUTPUT_FOLDER/${base}.Aligned.sortedByCoord.bam" \
       	"$OUTPUT_FOLDER/${base}.raw.bam" && \
       	rm "$OUTPUT_FOLDER/${base}.raw.bam" && \
	samtools index "$OUTPUT_FOLDER/${base}.Aligned.sortedByCoord.bam"

echo "Alignment Finished" >&2
