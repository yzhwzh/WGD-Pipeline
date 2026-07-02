# facets.smk — FACETS 规则

rule run_facets:
    input:
        tumor_bam=lambda w: next(s["tumor_bam"] for s in samples if s["sample_id"] == w.sample),
        normal_bam=lambda w: next(s["normal_bam"] for s in samples if s["sample_id"] == w.sample),
    output:
        pileup=os.path.join(outdir, "FACETS/{sample}.csv.gz"),
        vcf=os.path.join(outdir, "FACETS/{sample}.vcf.gz"),
        segments=os.path.join(outdir, "FACETS/{sample}_segment.txt"),
        purity=os.path.join(outdir, "FACETS/{sample}_purity.txt"),
        cnv_plot=os.path.join(outdir, "FACETS/{sample}.cnv.png"),
        spider_plot=os.path.join(outdir, "FACETS/{sample}.spider.pdf"),
    params:
        snp_vcf=lambda w: cfg_chr("facets", "snp_vcf",
            next(s["has_chr_prefix"] for s in samples if s["sample_id"] == w.sample)),
        snp_bed=lambda w: cfg_chr("facets", "snp_bed",
            next(s["has_chr_prefix"] for s in samples if s["sample_id"] == w.sample)),
        depth=cfg("facets", "depth"),
        cval=cfg("facets", "cval"),
        snp_nbhd=cfg("facets", "snp_nbhd") or "auto",
        gbuild=config.get("genome", "hg19"),
        seed=cfg("facets", "seed") or 12345,
        proc_min_nhet=cfg("facets", "proc_min_nhet") or 15,
        emcncf_min_nhet=cfg("facets", "emcncf_min_nhet") or 15,
        afhet=cfg("facets", "afhet") or 0.25,
        targets_arg=lambda w: ("--targets " + cfg_chr("facets", "snp_bed",
            next(s["has_chr_prefix"] for s in samples if s["sample_id"] == w.sample))) if cfg_chr("facets", "snp_bed",
            next(s["has_chr_prefix"] for s in samples if s["sample_id"] == w.sample)) else "",
        mapq=5, baq=10,
    threads: config.get("threads", 8)
    shell:
        "mkdir -p {outdir}/logs && "
        "Rscript workflow/scripts/cnv_facets.R "
        "-t {input.tumor_bam} -n {input.normal_bam} -vcf {params.snp_vcf} "
        "{params.targets_arg} "
        "--snp-nprocs {threads} -o {outdir}/FACETS/{wildcards.sample} "
        "--depth {params.depth} --cval {params.cval} "
        "--gbuild {params.gbuild} --rnd-seed {params.seed} "
        "--nbhd-snp {params.snp_nbhd} "
        "--snp-mapq {params.mapq} --snp-baq {params.baq} "
        "--proc-min-nhet {params.proc_min_nhet} "
        "--emcncf-min-nhet {params.emcncf_min_nhet} "
        "--afhet {params.afhet} "
        "2>&1 | tee {outdir}/logs/{wildcards.sample}_facets.log"
