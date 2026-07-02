# sequenza.smk — Sequenza 规则

rule bam2seqz:
    input:
        tumor_bam=lambda w: next(s["tumor_bam"] for s in samples if s["sample_id"] == w.sample),
        normal_bam=lambda w: next(s["normal_bam"] for s in samples if s["sample_id"] == w.sample),
    output:
        seqz_raw=os.path.join(outdir, "Sequenza/{sample}.seqz"),
    params:
        fasta=lambda w: cfg_chr("", "fasta",
            next(s["has_chr_prefix"] for s in samples if s["sample_id"] == w.sample)),
        gc=lambda w: cfg_chr("sequenza", "gc",
            next(s["has_chr_prefix"] for s in samples if s["sample_id"] == w.sample)) or cfg_chr("", "sequenza_gc",
            next(s["has_chr_prefix"] for s in samples if s["sample_id"] == w.sample)),
        min_depth=cfg("sequenza", "min_depth") or 0,
        chroms=lambda w: " ".join(next(s["chroms"] for s in samples if s["sample_id"] == w.sample)),
        first_chr=lambda w: next(s["chroms"] for s in samples if s["sample_id"] == w.sample)[0],
    threads: config.get("threads", 8)
    shell:
        "sequenza-utils bam2seqz -n {input.normal_bam} -t {input.tumor_bam} "
        "--fasta {params.fasta} -gc {params.gc} -C {params.chroms} --parallel {threads} "
        "-N {params.min_depth} "
        "-o {outdir}/Sequenza/{wildcards.sample} && "
        "head -n 1 {outdir}/Sequenza/{wildcards.sample}_{params.first_chr} > {output.seqz_raw} && "
        "for i in {params.chroms}; do "
        "tail -n +2 {outdir}/Sequenza/{wildcards.sample}_$i >> {output.seqz_raw}; "
        "rm -f {outdir}/Sequenza/{wildcards.sample}_$i; done"

rule seqz_bed_filter:
    input:
        seqz_raw=os.path.join(outdir, "Sequenza/{sample}.seqz"),
    output:
        seqz_filt=os.path.join(outdir, "Sequenza/{sample}.filt.seqz"),
    params:
        target_bed=lambda w: cfg_chr("sequenza", "target_bed",
            next(s["has_chr_prefix"] for s in samples if s["sample_id"] == w.sample)),
    run:
        bed = params.target_bed
        if not bed:
            shell("cp {input.seqz_raw} {output.seqz_filt}")
        else:
            shell("bgzip -f {input.seqz_raw} && "
                  "tabix -s 1 -b 2 -e 2 -S 1 {input.seqz_raw}.gz && "
                  "tabix {input.seqz_raw}.gz -R {bed} > {output.seqz_filt}")

rule seqz_binning:
    input: os.path.join(outdir, "Sequenza/{sample}.filt.seqz")
    output:
        seqz_bin=os.path.join(outdir, "Sequenza/{sample}.bin.seqz.gz")
    params:
        window=cfg("sequenza", "window"),
    shell:
        "sequenza-utils seqz_binning --seqz {input} -w {params.window} -o {output} && rm -f {input}"

rule run_sequenza:
    input: os.path.join(outdir, "Sequenza/{sample}.bin.seqz.gz")
    output:
        segments=os.path.join(outdir, "Sequenza/{sample}/{sample}_segments.txt"),
        solutions=os.path.join(outdir, "Sequenza/{sample}/{sample}_alternative_solutions.txt"),
    params:
        gamma=cfg("sequenza", "gamma"),
        kmin=cfg("sequenza", "kmin") or 15,
        prior=cfg("sequenza", "prior"),
    shell:
        "Rscript workflow/scripts/sequenza.R {input} {outdir}/Sequenza/{wildcards.sample} "
        "{params.gamma} {params.kmin} {params.prior} "
        "2>&1 | tee {outdir}/logs/{wildcards.sample}_sequenza.log"
