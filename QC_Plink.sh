# !/bin/bash
# Explanation for choises:
# Shing Wan Choi et al 2020 (A guide to performing Polygenic Risk Score analyses) recommend 
# genotyping rate > 0.99
# sample missingness < 0.02,
# heterozygosity P > 1e-6
# minor allele frequency (MAF) > 1% 
# imputation ‘info score’ > 0.8. ## No info available 

# Remove SNP with genotyping rate > 0.99
plink \
  --bfile DDI_jun25C \
  --geno 0.01 \
  --make-bed \
  --out DDI_step1_geno99

# Remove samples with missingness < 0.02
plink \
  --bfile DDI_step1_geno99 \
  --mind 0.02 \
  --make-bed \
  --out DDI_step2_mind98

#  Create DDI_step3_het.het file to feed to Rscript to identify outliers in heterozygosity
plink \
  --bfile DDI_step2_mind98 \
  --het \
  --out DDI_step3_het  

# # Identify heterozygosity outliers (P < 1e-6) and write DDI_het_outliers.txt for PLINK
Rscript QC_Plink.R

# Remove individuals flagged as heterozygosity outliers and create cleaned dataset
plink \
  --bfile DDI_step2_mind98 \
  --remove DDI_het_outliers.txt \
  --make-bed \
  --out DDI_step4_nohetout

# Filter out variants with minor allele frequency < 1% (keep MAF ≥ 0.01)
plink \
  --bfile DDI_step4_nohetout \
  --maf 0.01 \
  --make-bed \
  --out DDI_step5_maf01  

# No Info score available - this is skipped for now