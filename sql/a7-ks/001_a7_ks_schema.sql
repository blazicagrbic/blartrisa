/*
    A7 KS report - schema objects
    Target platform: Microsoft SQL Server

    The script creates the data domains, mapping tables, analytics storage,
    aggregation output and validations needed by the NBS A7 interest-rate report.
*/

SET XACT_ABORT ON;
GO

IF SCHEMA_ID(N'a7') IS NULL
    EXEC(N'CREATE SCHEMA a7');
GO

IF OBJECT_ID(N'a7.attribute_definition', N'U') IS NULL
BEGIN
    CREATE TABLE a7.attribute_definition
    (
        attribute_no        tinyint       NOT NULL,
        attribute_key       varchar(64)   NOT NULL,
        attribute_name      nvarchar(200) NOT NULL,
        code_length         tinyint       NOT NULL,
        start_position      tinyint       NOT NULL,
        end_position        tinyint       NOT NULL,
        is_new_methodology  bit           NOT NULL CONSTRAINT DF_a7_attribute_definition_is_new DEFAULT (0),
        existed_before      bit           NOT NULL CONSTRAINT DF_a7_attribute_definition_existed_before DEFAULT (0),
        is_active           bit           NOT NULL CONSTRAINT DF_a7_attribute_definition_is_active DEFAULT (1),
        CONSTRAINT PK_a7_attribute_definition PRIMARY KEY (attribute_no),
        CONSTRAINT UQ_a7_attribute_definition_key UNIQUE (attribute_key),
        CONSTRAINT CK_a7_attribute_definition_length CHECK (code_length > 0 AND end_position >= start_position)
    );
END;
GO

IF OBJECT_ID(N'a7.code_dictionary', N'U') IS NULL
BEGIN
    CREATE TABLE a7.code_dictionary
    (
        attribute_no    tinyint        NOT NULL,
        code            varchar(3)     NOT NULL,
        code_name       nvarchar(500)  NOT NULL,
        source_note     nvarchar(500)  NULL,
        valid_from      date           NOT NULL CONSTRAINT DF_a7_code_dictionary_valid_from DEFAULT ('19000101'),
        valid_to        date           NULL,
        is_active       bit            NOT NULL CONSTRAINT DF_a7_code_dictionary_is_active DEFAULT (1),
        CONSTRAINT PK_a7_code_dictionary PRIMARY KEY (attribute_no, code, valid_from),
        CONSTRAINT FK_a7_code_dictionary_attribute FOREIGN KEY (attribute_no) REFERENCES a7.attribute_definition(attribute_no)
    );
END;
GO

IF OBJECT_ID(N'a7.code_matrix', N'U') IS NULL
BEGIN
    CREATE TABLE a7.code_matrix
    (
        report_type_code    varchar(1)    NOT NULL,
        instrument_code     varchar(2)    NOT NULL,
        attribute_no        tinyint       NOT NULL,
        rule_code           varchar(16)   NOT NULL,
        default_code        varchar(3)    NULL,
        source_note         nvarchar(500) NULL,
        valid_from          date          NOT NULL CONSTRAINT DF_a7_code_matrix_valid_from DEFAULT ('19000101'),
        valid_to            date          NULL,
        is_active           bit           NOT NULL CONSTRAINT DF_a7_code_matrix_is_active DEFAULT (1),
        CONSTRAINT PK_a7_code_matrix PRIMARY KEY (report_type_code, instrument_code, attribute_no, valid_from),
        CONSTRAINT FK_a7_code_matrix_attribute FOREIGN KEY (attribute_no) REFERENCES a7.attribute_definition(attribute_no),
        CONSTRAINT CK_a7_code_matrix_rule CHECK (rule_code IN ('REQUIRED', 'OPTIONAL', 'NOT_APPLICABLE'))
    );
END;
GO

IF OBJECT_ID(N'a7.instrument_account_map', N'U') IS NULL
BEGIN
    CREATE TABLE a7.instrument_account_map
    (
        map_id              bigint        IDENTITY(1,1) NOT NULL,
        report_type_code    varchar(1)    NULL,
        instrument_code     varchar(2)    NOT NULL,
        account_mask        varchar(32)   NOT NULL,
        sskr_vp_code        varchar(8)    NULL,
        sskr_ir_code        varchar(8)    NULL,
        description         nvarchar(500) NULL,
        priority_no         int           NOT NULL CONSTRAINT DF_a7_instrument_account_map_priority DEFAULT (100),
        valid_from          date          NOT NULL CONSTRAINT DF_a7_instrument_account_map_valid_from DEFAULT ('19000101'),
        valid_to            date          NULL,
        is_active           bit           NOT NULL CONSTRAINT DF_a7_instrument_account_map_is_active DEFAULT (1),
        created_at          datetime2(0)  NOT NULL CONSTRAINT DF_a7_instrument_account_map_created_at DEFAULT (sysdatetime()),
        CONSTRAINT PK_a7_instrument_account_map PRIMARY KEY (map_id),
        CONSTRAINT CK_a7_instrument_account_map_report CHECK (report_type_code IS NULL OR report_type_code IN ('1','2'))
    );
END;
GO

IF OBJECT_ID(N'a7.internal_mapping', N'U') IS NULL
BEGIN
    CREATE TABLE a7.internal_mapping
    (
        mapping_id          bigint        IDENTITY(1,1) NOT NULL,
        attribute_no        tinyint       NOT NULL,
        source_system       varchar(64)   NOT NULL,
        account_mask        varchar(32)   NULL,
        product_code        varchar(64)   NULL,
        contract_type_code  varchar(64)   NULL,
        purpose_code        varchar(64)   NULL,
        customer_type_code  varchar(64)   NULL,
        result_code         varchar(3)    NOT NULL,
        description         nvarchar(500) NULL,
        priority_no         int           NOT NULL CONSTRAINT DF_a7_internal_mapping_priority DEFAULT (100),
        valid_from          date          NOT NULL CONSTRAINT DF_a7_internal_mapping_valid_from DEFAULT ('19000101'),
        valid_to            date          NULL,
        is_active           bit           NOT NULL CONSTRAINT DF_a7_internal_mapping_is_active DEFAULT (1),
        CONSTRAINT PK_a7_internal_mapping PRIMARY KEY (mapping_id),
        CONSTRAINT FK_a7_internal_mapping_attribute FOREIGN KEY (attribute_no) REFERENCES a7.attribute_definition(attribute_no)
    );
END;
GO

IF OBJECT_ID(N'a7.maturity_bucket', N'U') IS NULL
BEGIN
    CREATE TABLE a7.maturity_bucket
    (
        code                varchar(2)    NOT NULL,
        min_days_inclusive  int           NULL,
        max_days_inclusive  int           NULL,
        bucket_name         nvarchar(300) NOT NULL,
        valid_from          date          NOT NULL CONSTRAINT DF_a7_maturity_bucket_valid_from DEFAULT ('19000101'),
        valid_to            date          NULL,
        CONSTRAINT PK_a7_maturity_bucket PRIMARY KEY (code, valid_from)
    );
END;
GO

IF OBJECT_ID(N'a7.loan_size_bucket', N'U') IS NULL
BEGIN
    CREATE TABLE a7.loan_size_bucket
    (
        code                    varchar(2)     NOT NULL,
        min_eur_exclusive       decimal(19, 2) NULL,
        max_eur_inclusive       decimal(19, 2) NULL,
        bucket_name             nvarchar(300)  NOT NULL,
        valid_from              date           NOT NULL CONSTRAINT DF_a7_loan_size_bucket_valid_from DEFAULT ('19000101'),
        valid_to                date           NULL,
        CONSTRAINT PK_a7_loan_size_bucket PRIMARY KEY (code, valid_from)
    );
END;
GO

IF OBJECT_ID(N'a7.client_classification', N'U') IS NULL
BEGIN
    CREATE TABLE a7.client_classification
    (
        client_id                       varchar(64)   NOT NULL,
        valid_from                      date          NOT NULL,
        valid_to                        date          NULL,
        a7_sector_code                  varchar(2)    NULL,
        a7_activity_code                varchar(3)    NULL,
        has_active_housing_loan_flag    bit           NULL,
        source_system                   varchar(64)   NULL,
        source_reference                varchar(128)  NULL,
        loaded_at                       datetime2(0)  NOT NULL CONSTRAINT DF_a7_client_classification_loaded_at DEFAULT (sysdatetime()),
        CONSTRAINT PK_a7_client_classification PRIMARY KEY (client_id, valid_from)
    );
END;
GO

IF OBJECT_ID(N'a7.force_override', N'U') IS NULL
BEGIN
    CREATE TABLE a7.force_override
    (
        override_id         bigint        IDENTITY(1,1) NOT NULL,
        report_date         date          NOT NULL,
        contract_id         varchar(64)   NULL,
        account_number      varchar(64)   NULL,
        client_id           varchar(64)   NULL,
        attribute_no        tinyint       NOT NULL,
        forced_code         varchar(3)    NOT NULL,
        reason              nvarchar(1000) NOT NULL,
        requested_by        varchar(128)  NULL,
        approved_by         varchar(128)  NULL,
        is_active           bit           NOT NULL CONSTRAINT DF_a7_force_override_is_active DEFAULT (1),
        created_at          datetime2(0)  NOT NULL CONSTRAINT DF_a7_force_override_created_at DEFAULT (sysdatetime()),
        CONSTRAINT PK_a7_force_override PRIMARY KEY (override_id),
        CONSTRAINT FK_a7_force_override_attribute FOREIGN KEY (attribute_no) REFERENCES a7.attribute_definition(attribute_no)
    );
END;
GO

IF OBJECT_ID(N'a7.analytics_entry', N'U') IS NULL
BEGIN
    CREATE TABLE a7.analytics_entry
    (
        analytics_id                    bigint         IDENTITY(1,1) NOT NULL,
        report_date                     date           NOT NULL,
        source_system                   varchar(64)    NOT NULL,
        source_record_id                varchar(128)   NULL,
        contract_id                     varchar(64)    NULL,
        account_number                  varchar(64)    NULL,
        account_group                   varchar(16)    NULL,
        client_id                       varchar(64)    NULL,
        customer_name                   nvarchar(250)  NULL,
        source_currency_code            varchar(3)     NULL,
        original_amount                 decimal(19, 2) NULL,
        amount_rsd                      decimal(19, 2) NULL,
        amount_eur                      decimal(19, 2) NULL,
        nominal_interest_rate           decimal(12, 6) NULL,
        effective_interest_rate         decimal(12, 6) NULL,
        interest_margin                 decimal(12, 6) NULL,
        auks_udeks_rate                 decimal(12, 6) NULL,
        sskr_vp_orig                    varchar(8)     NULL,
        sskr_ir_orig                    varchar(8)     NULL,
        sskr_uzr_vs_orig                varchar(8)     NULL,
        sskr_vlp_orig                   varchar(8)     NULL,
        sskr_pvz_orig                   varchar(8)     NULL,
        sskr_so_orig                    varchar(8)     NULL,
        report_type_code                varchar(1)     NULL,
        report_type_orig                varchar(64)    NULL,
        instrument_code                 varchar(2)     NULL,
        instrument_orig                 varchar(64)    NULL,
        sector_code                     varchar(2)     NULL,
        sector_orig                     varchar(64)    NULL,
        currency_code                   varchar(2)     NULL,
        currency_orig                   varchar(64)    NULL,
        currency_risk_code              varchar(2)     NULL,
        currency_risk_orig              varchar(64)    NULL,
        interest_risk_code              varchar(2)     NULL,
        interest_risk_orig              varchar(64)    NULL,
        maturity_code                   varchar(2)     NULL,
        maturity_orig                   varchar(64)    NULL,
        housing_loan_type_code          varchar(2)     NULL,
        housing_loan_type_orig          varchar(64)    NULL,
        first_housing_loan_code         varchar(1)     NULL,
        first_housing_loan_orig         varchar(64)    NULL,
        consumer_loan_type_code         varchar(2)     NULL,
        consumer_loan_type_orig         varchar(64)    NULL,
        other_loan_type_code            varchar(2)     NULL,
        other_loan_type_orig            varchar(64)    NULL,
        lending_type_code               varchar(2)     NULL,
        lending_type_orig               varchar(64)    NULL,
        online_product_code             varchar(1)     NULL,
        online_product_orig             varchar(64)    NULL,
        loan_characteristic_code        varchar(2)     NULL,
        loan_characteristic_orig        varchar(64)    NULL,
        interest_rate_type_code         varchar(1)     NULL,
        interest_rate_type_orig         varchar(64)    NULL,
        legal_entity_size_code          varchar(1)     NULL,
        legal_entity_size_orig          varchar(64)    NULL,
        related_party_code              varchar(1)     NULL,
        related_party_orig              varchar(64)    NULL,
        sustainable_finance_code        varchar(2)     NULL,
        sustainable_finance_orig        varchar(64)    NULL,
        funding_source_code             varchar(2)     NULL,
        funding_source_orig             varchar(64)    NULL,
        activity_area_code              varchar(3)     NULL,
        activity_area_orig              varchar(64)    NULL,
        collateral_code                 varchar(2)     NULL,
        collateral_orig                 varchar(64)    NULL,
        region_code                     varchar(1)     NULL,
        region_orig                     varchar(64)    NULL,
        notice_period_code              varchar(1)     NULL,
        notice_period_orig              varchar(64)    NULL,
        rate_variability_code           varchar(2)     NULL,
        rate_variability_orig           varchar(64)    NULL,
        problem_loan_code               varchar(1)     NULL,
        problem_loan_orig               varchar(64)    NULL,
        ipfks_code                      varchar(2)     NULL,
        ipfks_orig                      varchar(64)    NULL,
        loan_size_code                  varchar(2)     NULL,
        loan_size_orig                  varchar(64)    NULL,
        contract_type_code              varchar(1)     NULL,
        contract_type_orig              varchar(64)    NULL,
        contract_subtype_code           varchar(1)     NULL,
        contract_subtype_orig           varchar(64)    NULL,
        penalty_interest_code           varchar(1)     NULL,
        penalty_interest_orig           varchar(64)    NULL,
        a7_code                         varchar(49)    NULL,
        created_at                      datetime2(0)   NOT NULL CONSTRAINT DF_a7_analytics_entry_created_at DEFAULT (sysdatetime()),
        updated_at                      datetime2(0)   NULL,
        CONSTRAINT PK_a7_analytics_entry PRIMARY KEY (analytics_id)
    );

    CREATE INDEX IX_a7_analytics_entry_report_date ON a7.analytics_entry(report_date);
    CREATE INDEX IX_a7_analytics_entry_report_code ON a7.analytics_entry(report_date, a7_code);
END;
GO

IF OBJECT_ID(N'a7.report_row', N'U') IS NULL
BEGIN
    CREATE TABLE a7.report_row
    (
        report_date                     date           NOT NULL,
        a7_code                         varchar(49)    NOT NULL,
        auks_udeks_rate                 decimal(12, 6) NULL,
        nominal_interest_rate           decimal(12, 6) NULL,
        effective_interest_rate         decimal(12, 6) NULL,
        interest_margin                 decimal(12, 6) NULL,
        amount_rsd                      decimal(19, 2) NOT NULL,
        row_count                       int            NOT NULL,
        created_at                      datetime2(0)   NOT NULL CONSTRAINT DF_a7_report_row_created_at DEFAULT (sysdatetime()),
        CONSTRAINT PK_a7_report_row PRIMARY KEY (report_date, a7_code)
    );
END;
GO

IF OBJECT_ID(N'a7.validation_issue', N'U') IS NULL
BEGIN
    CREATE TABLE a7.validation_issue
    (
        issue_id            bigint         IDENTITY(1,1) NOT NULL,
        report_date         date           NOT NULL,
        analytics_id        bigint         NULL,
        attribute_no        tinyint        NULL,
        issue_code          varchar(64)    NOT NULL,
        issue_message       nvarchar(1000) NOT NULL,
        created_at          datetime2(0)   NOT NULL CONSTRAINT DF_a7_validation_issue_created_at DEFAULT (sysdatetime()),
        CONSTRAINT PK_a7_validation_issue PRIMARY KEY (issue_id),
        CONSTRAINT FK_a7_validation_issue_analytics FOREIGN KEY (analytics_id) REFERENCES a7.analytics_entry(analytics_id),
        CONSTRAINT FK_a7_validation_issue_attribute FOREIGN KEY (attribute_no) REFERENCES a7.attribute_definition(attribute_no)
    );

    CREATE INDEX IX_a7_validation_issue_report_date ON a7.validation_issue(report_date);
END;
GO

CREATE OR ALTER FUNCTION a7.fn_build_a7_code (@analytics_id bigint)
RETURNS varchar(49)
AS
BEGIN
    DECLARE @a7_code varchar(49);

    SELECT @a7_code = CONCAT(
        report_type_code,
        instrument_code,
        sector_code,
        currency_code,
        currency_risk_code,
        interest_risk_code,
        maturity_code,
        housing_loan_type_code,
        first_housing_loan_code,
        consumer_loan_type_code,
        other_loan_type_code,
        lending_type_code,
        online_product_code,
        loan_characteristic_code,
        interest_rate_type_code,
        legal_entity_size_code,
        related_party_code,
        sustainable_finance_code,
        funding_source_code,
        activity_area_code,
        collateral_code,
        region_code,
        notice_period_code,
        rate_variability_code,
        problem_loan_code,
        ipfks_code,
        loan_size_code,
        contract_type_code,
        contract_subtype_code,
        penalty_interest_code
    )
    FROM a7.analytics_entry
    WHERE analytics_id = @analytics_id;

    RETURN @a7_code;
END;
GO

CREATE OR ALTER PROCEDURE a7.usp_refresh_a7_codes
    @report_date date
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE e
        SET a7_code = a7.fn_build_a7_code(e.analytics_id),
            updated_at = sysdatetime()
    FROM a7.analytics_entry e
    WHERE e.report_date = @report_date;
END;
GO

CREATE OR ALTER PROCEDURE a7.usp_refresh_a7_report
    @report_date date
AS
BEGIN
    SET NOCOUNT ON;

    EXEC a7.usp_refresh_a7_codes @report_date = @report_date;

    DELETE FROM a7.report_row
    WHERE report_date = @report_date;

    INSERT INTO a7.report_row
    (
        report_date,
        a7_code,
        auks_udeks_rate,
        nominal_interest_rate,
        effective_interest_rate,
        interest_margin,
        amount_rsd,
        row_count
    )
    SELECT
        e.report_date,
        e.a7_code,
        CAST(SUM(ISNULL(e.amount_rsd, 0) * ISNULL(e.auks_udeks_rate, 0)) / NULLIF(SUM(ISNULL(e.amount_rsd, 0)), 0) AS decimal(12, 6)),
        CAST(SUM(ISNULL(e.amount_rsd, 0) * ISNULL(e.nominal_interest_rate, 0)) / NULLIF(SUM(ISNULL(e.amount_rsd, 0)), 0) AS decimal(12, 6)),
        CAST(SUM(ISNULL(e.amount_rsd, 0) * ISNULL(e.effective_interest_rate, 0)) / NULLIF(SUM(ISNULL(e.amount_rsd, 0)), 0) AS decimal(12, 6)),
        CAST(SUM(ISNULL(e.amount_rsd, 0) * ISNULL(e.interest_margin, 0)) / NULLIF(SUM(ISNULL(e.amount_rsd, 0)), 0) AS decimal(12, 6)),
        SUM(ISNULL(e.amount_rsd, 0)),
        COUNT(*)
    FROM a7.analytics_entry e
    WHERE e.report_date = @report_date
      AND e.a7_code IS NOT NULL
    GROUP BY e.report_date, e.a7_code;
END;
GO

CREATE OR ALTER PROCEDURE a7.usp_validate_a7_analytics
    @report_date date
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM a7.validation_issue
    WHERE report_date = @report_date;

    EXEC a7.usp_refresh_a7_codes @report_date = @report_date;

    INSERT INTO a7.validation_issue (report_date, analytics_id, issue_code, issue_message)
    SELECT
        e.report_date,
        e.analytics_id,
        'A7_CODE_LENGTH',
        CONCAT('A7 code must contain 49 characters. Current length: ', COALESCE(CONVERT(varchar(10), LEN(e.a7_code)), 'NULL'))
    FROM a7.analytics_entry e
    WHERE e.report_date = @report_date
      AND (e.a7_code IS NULL OR LEN(e.a7_code) <> 49);

    WITH attribute_values AS
    (
        SELECT
            e.report_date,
            e.analytics_id,
            e.report_type_code,
            e.instrument_code,
            v.attribute_no,
            v.attribute_code
        FROM a7.analytics_entry e
        CROSS APPLY (VALUES
            (1, e.report_type_code),
            (2, e.instrument_code),
            (3, e.sector_code),
            (4, e.currency_code),
            (5, e.currency_risk_code),
            (6, e.interest_risk_code),
            (7, e.maturity_code),
            (8, e.housing_loan_type_code),
            (9, e.first_housing_loan_code),
            (10, e.consumer_loan_type_code),
            (11, e.other_loan_type_code),
            (12, e.lending_type_code),
            (13, e.online_product_code),
            (14, e.loan_characteristic_code),
            (15, e.interest_rate_type_code),
            (16, e.legal_entity_size_code),
            (17, e.related_party_code),
            (18, e.sustainable_finance_code),
            (19, e.funding_source_code),
            (20, e.activity_area_code),
            (21, e.collateral_code),
            (22, e.region_code),
            (23, e.notice_period_code),
            (24, e.rate_variability_code),
            (25, e.problem_loan_code),
            (26, e.ipfks_code),
            (27, e.loan_size_code),
            (28, e.contract_type_code),
            (29, e.contract_subtype_code),
            (30, e.penalty_interest_code)
        ) v(attribute_no, attribute_code)
        WHERE e.report_date = @report_date
    )
    INSERT INTO a7.validation_issue (report_date, analytics_id, attribute_no, issue_code, issue_message)
    SELECT
        av.report_date,
        av.analytics_id,
        av.attribute_no,
        'ATTRIBUTE_LENGTH',
        CONCAT('Attribute ', av.attribute_no, ' must contain ', ad.code_length, ' character(s). Value: ', COALESCE(av.attribute_code, 'NULL'))
    FROM attribute_values av
    INNER JOIN a7.attribute_definition ad
        ON ad.attribute_no = av.attribute_no
    WHERE NULLIF(av.attribute_code, '') IS NOT NULL
      AND LEN(av.attribute_code) <> ad.code_length;

    WITH attribute_values AS
    (
        SELECT
            e.report_date,
            e.analytics_id,
            v.attribute_no,
            v.attribute_code
        FROM a7.analytics_entry e
        CROSS APPLY (VALUES
            (1, e.report_type_code),
            (2, e.instrument_code),
            (3, e.sector_code),
            (4, e.currency_code),
            (5, e.currency_risk_code),
            (6, e.interest_risk_code),
            (7, e.maturity_code),
            (8, e.housing_loan_type_code),
            (9, e.first_housing_loan_code),
            (10, e.consumer_loan_type_code),
            (11, e.other_loan_type_code),
            (12, e.lending_type_code),
            (13, e.online_product_code),
            (14, e.loan_characteristic_code),
            (15, e.interest_rate_type_code),
            (16, e.legal_entity_size_code),
            (17, e.related_party_code),
            (18, e.sustainable_finance_code),
            (19, e.funding_source_code),
            (20, e.activity_area_code),
            (21, e.collateral_code),
            (22, e.region_code),
            (23, e.notice_period_code),
            (24, e.rate_variability_code),
            (25, e.problem_loan_code),
            (26, e.ipfks_code),
            (27, e.loan_size_code),
            (28, e.contract_type_code),
            (29, e.contract_subtype_code),
            (30, e.penalty_interest_code)
        ) v(attribute_no, attribute_code)
        WHERE e.report_date = @report_date
    )
    INSERT INTO a7.validation_issue (report_date, analytics_id, attribute_no, issue_code, issue_message)
    SELECT
        av.report_date,
        av.analytics_id,
        av.attribute_no,
        'UNKNOWN_DICTIONARY_CODE',
        CONCAT('Code ', av.attribute_code, ' is not active in A7 dictionary for attribute ', av.attribute_no)
    FROM attribute_values av
    WHERE NULLIF(av.attribute_code, '') IS NOT NULL
      AND NOT EXISTS
      (
          SELECT 1
          FROM a7.code_dictionary cd
          WHERE cd.attribute_no = av.attribute_no
            AND cd.code = av.attribute_code
            AND cd.is_active = 1
            AND av.report_date >= cd.valid_from
            AND (cd.valid_to IS NULL OR av.report_date <= cd.valid_to)
      );

    WITH attribute_values AS
    (
        SELECT
            e.report_date,
            e.analytics_id,
            e.report_type_code,
            e.instrument_code,
            v.attribute_no,
            v.attribute_code
        FROM a7.analytics_entry e
        CROSS APPLY (VALUES
            (1, e.report_type_code),
            (2, e.instrument_code),
            (3, e.sector_code),
            (4, e.currency_code),
            (5, e.currency_risk_code),
            (6, e.interest_risk_code),
            (7, e.maturity_code),
            (8, e.housing_loan_type_code),
            (9, e.first_housing_loan_code),
            (10, e.consumer_loan_type_code),
            (11, e.other_loan_type_code),
            (12, e.lending_type_code),
            (13, e.online_product_code),
            (14, e.loan_characteristic_code),
            (15, e.interest_rate_type_code),
            (16, e.legal_entity_size_code),
            (17, e.related_party_code),
            (18, e.sustainable_finance_code),
            (19, e.funding_source_code),
            (20, e.activity_area_code),
            (21, e.collateral_code),
            (22, e.region_code),
            (23, e.notice_period_code),
            (24, e.rate_variability_code),
            (25, e.problem_loan_code),
            (26, e.ipfks_code),
            (27, e.loan_size_code),
            (28, e.contract_type_code),
            (29, e.contract_subtype_code),
            (30, e.penalty_interest_code)
        ) v(attribute_no, attribute_code)
        WHERE e.report_date = @report_date
    )
    INSERT INTO a7.validation_issue (report_date, analytics_id, attribute_no, issue_code, issue_message)
    SELECT
        av.report_date,
        av.analytics_id,
        av.attribute_no,
        'MATRIX_REQUIRED_VALUE',
        CONCAT('Required A7 matrix attribute ', av.attribute_no, ' is not populated.')
    FROM attribute_values av
    INNER JOIN a7.code_matrix cm
        ON cm.report_type_code = av.report_type_code
       AND cm.instrument_code = av.instrument_code
       AND cm.attribute_no = av.attribute_no
       AND cm.is_active = 1
       AND av.report_date >= cm.valid_from
       AND (cm.valid_to IS NULL OR av.report_date <= cm.valid_to)
    WHERE cm.rule_code = 'REQUIRED'
      AND NULLIF(av.attribute_code, '') IS NULL;

    WITH attribute_values AS
    (
        SELECT
            e.report_date,
            e.analytics_id,
            e.report_type_code,
            e.instrument_code,
            v.attribute_no,
            v.attribute_code
        FROM a7.analytics_entry e
        CROSS APPLY (VALUES
            (1, e.report_type_code),
            (2, e.instrument_code),
            (3, e.sector_code),
            (4, e.currency_code),
            (5, e.currency_risk_code),
            (6, e.interest_risk_code),
            (7, e.maturity_code),
            (8, e.housing_loan_type_code),
            (9, e.first_housing_loan_code),
            (10, e.consumer_loan_type_code),
            (11, e.other_loan_type_code),
            (12, e.lending_type_code),
            (13, e.online_product_code),
            (14, e.loan_characteristic_code),
            (15, e.interest_rate_type_code),
            (16, e.legal_entity_size_code),
            (17, e.related_party_code),
            (18, e.sustainable_finance_code),
            (19, e.funding_source_code),
            (20, e.activity_area_code),
            (21, e.collateral_code),
            (22, e.region_code),
            (23, e.notice_period_code),
            (24, e.rate_variability_code),
            (25, e.problem_loan_code),
            (26, e.ipfks_code),
            (27, e.loan_size_code),
            (28, e.contract_type_code),
            (29, e.contract_subtype_code),
            (30, e.penalty_interest_code)
        ) v(attribute_no, attribute_code)
        WHERE e.report_date = @report_date
    )
    INSERT INTO a7.validation_issue (report_date, analytics_id, attribute_no, issue_code, issue_message)
    SELECT
        av.report_date,
        av.analytics_id,
        av.attribute_no,
        'MATRIX_NOT_APPLICABLE_VALUE',
        CONCAT('Not-applicable A7 matrix attribute ', av.attribute_no, ' is populated with ', av.attribute_code, '.')
    FROM attribute_values av
    INNER JOIN a7.code_matrix cm
        ON cm.report_type_code = av.report_type_code
       AND cm.instrument_code = av.instrument_code
       AND cm.attribute_no = av.attribute_no
       AND cm.is_active = 1
       AND av.report_date >= cm.valid_from
       AND (cm.valid_to IS NULL OR av.report_date <= cm.valid_to)
    WHERE cm.rule_code = 'NOT_APPLICABLE'
      AND NULLIF(av.attribute_code, '') IS NOT NULL
      AND (cm.default_code IS NULL OR av.attribute_code <> cm.default_code);
END;
GO
