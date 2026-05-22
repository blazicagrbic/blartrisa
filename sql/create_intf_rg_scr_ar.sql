CREATE TABLE [dbo].[INTF_RG_SCR_AR] (
    [MSR_PRD_ID] INT NOT NULL, -- Vremenski period u formatu yyyymmdd
    [IP_UNQ_ID_BNK] NVARCHAR(8) NOT NULL, -- Jedinstvena oznaka banke
    [SCR_AR_UNQ_ID] NVARCHAR(50) NOT NULL, -- Jedinstvena oznaka sredstva obezbedjenja
    [SCR_PVDR_UNQ_ID] NVARCHAR(30) NOT NULL, -- Jedinstvena oznaka pruzioca kreditne zastite
    [Ins_Code] NVARCHAR(10) NULL, -- Sifra poduslovnog koda
    [SCR_AR_TP] NVARCHAR(2) NULL, -- Oznaka vrste sredstva obezbedjenja
    [SCR_AMT_TP] NVARCHAR(2) NULL, -- Vrsta vrednosti sredstva obezbedjenja
    [SCR_NMNL_AMT] DECIMAL(15, 0) NULL, -- Vrednost sredstva obezbedjenja
    [SCR_AMT_MTD_TP] NVARCHAR(2) NULL, -- Metod utvrdjivanja vrednosti sredstva obezbedjenja
    [SCR_ADR_CTY_ID] NVARCHAR(20) NULL, -- Mesto gde se nalazi nepokretnost
    [SCR_ASS_DT] INT NULL, -- Poslednji datum utvrdjivanja vrednosti sredstva obezbedjenja
    [SCR_DUE_DT] INT NULL, -- Datum dospeca sredstva obezbedjenja
    [SCR_INL_AMT] DECIMAL(18, 2) NULL, -- Inicijalna vrednost sredstva obezbedjenja
    [SCR_INL_AMT_DT] INT NULL -- Datum utvrdjivanja inicijalne vrednosti sredstva obezbedjenja
);
