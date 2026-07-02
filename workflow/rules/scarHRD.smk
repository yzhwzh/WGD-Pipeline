# scarHRD.smk — HRD 评分规则

rule scarHRD_ascat:
    input:
        segments=os.path.join(outdir, "ASCAT/{sample}/{sample}.segments.txt"),
    output:
        hrd=os.path.join(outdir, "ASCAT/{sample}/{sample}_HRD.txt"),
    params:
        out_prefix=os.path.join(outdir, "ASCAT/{sample}/{sample}"),
        genome=config.get("genome", "hg19"),
    shell:
        "Rscript workflow/scripts/scarHRD.R {input.segments} {params.out_prefix} ascat {params.genome}"

rule scarHRD_facets:
    input:
        segments=os.path.join(outdir, "FACETS/{sample}_segment.txt"),
    output:
        hrd=os.path.join(outdir, "FACETS/{sample}_HRD.txt"),
    params:
        out_prefix=os.path.join(outdir, "FACETS/{sample}"),
        genome=config.get("genome", "hg19"),
    shell:
        "Rscript workflow/scripts/scarHRD.R {input.segments} {params.out_prefix} facets {params.genome}"

rule scarHRD_sequenza:
    input:
        segments=os.path.join(outdir, "Sequenza/{sample}/{sample}_segments.txt"),
    output:
        hrd=os.path.join(outdir, "Sequenza/{sample}/{sample}_HRD.txt"),
    params:
        out_prefix=os.path.join(outdir, "Sequenza/{sample}/{sample}"),
        genome=config.get("genome", "hg19"),
    shell:
        "Rscript workflow/scripts/scarHRD.R {input.segments} {params.out_prefix} sequenza {params.genome}"
