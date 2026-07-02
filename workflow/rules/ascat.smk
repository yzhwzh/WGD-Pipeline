# ascat.smk — ASCAT 规则

rule run_ascat:
    input:
        tumor_bam=lambda w: next(s["tumor_bam"] for s in samples if s["sample_id"] == w.sample),
        normal_bam=lambda w: next(s["normal_bam"] for s in samples if s["sample_id"] == w.sample),
    output:
        segments=os.path.join(outdir, "ASCAT/{sample}/{sample}.segments.txt"),
        purity=os.path.join(outdir, "ASCAT/{sample}/{sample}_purity.txt"),
    params:
        ref_dir=lambda w: cfg_chr("ascat", "ref_dir",
            next(s["has_chr_prefix"] for s in samples if s["sample_id"] == w.sample)),
        gc=lambda w: cfg_chr("ascat", "gc",
            next(s["has_chr_prefix"] for s in samples if s["sample_id"] == w.sample)),
        rt=lambda w: cfg_chr("ascat", "rt",
            next(s["has_chr_prefix"] for s in samples if s["sample_id"] == w.sample)),
        snp_bed=lambda w: cfg_chr("ascat", "snp_bed",
            next(s["has_chr_prefix"] for s in samples if s["sample_id"] == w.sample)) or "NONE",
        ref_fasta=lambda w: cfg_chr("", "fasta",
            next(s["has_chr_prefix"] for s in samples if s["sample_id"] == w.sample)),
        gender=config.get("gender", "XX"),
        allelecounter=config.get("allelecounter", ""),
        penalty=cfg("ascat", "penalty"),
        gamma=cfg("ascat", "gamma") or 1,
        genome=config.get("genome", "hg19"),
        minCounts=cfg("ascat", "minCounts") or 10,
        min_base_qual=cfg("ascat", "min_base_qual") or 20,
        min_map_qual=cfg("ascat", "min_map_qual") or 35,
        outdir=lambda w: os.path.dirname(os.path.join(outdir, "ASCAT/{sample}/{sample}.segments.txt").format(sample=w.sample)),
    threads: config.get("threads", 8)
    shell:
        "Rscript workflow/scripts/ascat.R "
        "{input.tumor_bam} {input.normal_bam} {wildcards.sample} "
        "{params.ref_dir} {params.snp_bed} "
        "{params.outdir} "
        "{params.ref_fasta} {params.gender} {params.gc} {params.rt} "
        "{wildcards.sample} {threads} {params.gamma} {params.penalty} "
        "{params.genome} {params.minCounts} {params.min_base_qual} {params.min_map_qual} "
        "{params.allelecounter}"
