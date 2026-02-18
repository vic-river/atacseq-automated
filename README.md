master_script.sh is the brain of this operation. It uses a dependency system to direct files from and to new shell scripts for quality control, read alignment etc... Only launching jobs once the previous job is finished.

The scripts follow this order : 

1. cutadapt_slave : trims adapter sequences and primers
2. bowtie_slave : aligns DNA sequencing reads to the reference genome using bowtie2
3. mark_slave : marks duplicates and low quality reads
4. filter_slave : filters out the marked reads
5. bigwig_slave : converts the bam sequence to an indexed binary format for easy visualisation in UCSC, IGV etc...
6. peaks_slave : a peak calling script that uses macs2 to identify statistically significant read peaks in the atacseq data

all peaks are stored around here in an intermediary list 

7. consensus_slave : smashes all overlapping peaks into single wider peaks to obtain a high confidence set of open genomic regions
8. counts_slave : generates a count matrix in .txt format for R analysis or whatever else

hope this interests someone ig

P.S. i also added in my subsample maker. the bowtie job easily takes 2-3 hours on normal datasets. i recommend subsampling the data for faster execution and troubleshooting.
