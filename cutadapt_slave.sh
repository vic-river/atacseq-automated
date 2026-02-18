#!/bin/bash

#SBATCH --partition=shared-cpu
#SBATCH --mem=40G
#SBATCH --time=04:00:00
#SBATCH --cpus-per-task=8

set -e

##load modules
ml GCCcore/11.3.0 cutadapt/4.2

##Reconstruct paired end files from basename "$file"
R1="$file"
R2="${file/_R1_001/_R2_001}"

##basename for output 
base=$(basename "$file" _R1_001.fastq.gz)

##run cutadapt
cutadapt -j 8 \
	-a CTGTCTCTTATACACATCTCCGAGCCCACGAGAC \
	-A CTGTCTCTTATACACATCTGACGCTGCCGACGA \
       	-m 20 -O 5 \
       	-o "$OUTPUT_FOLDER/${base}_trimmed_R1_001.fastq.gz" \
	-p "$OUTPUT_FOLDER/${base}_trimmed_R2_001.fastq.gz" \
	"${R1}" "${R2}"


