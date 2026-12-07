# Singapore integrations and registries

Singapore is included in the same plugin and uses bundled bounded adapters, the host's authorised official-website research and supplied documents. The bundled servers now include bounded SSO/public-judgment retrieval, ACRA open-data and account-contract lookup, and IRAS GST adapters. See [regional connector setup](../../integrations/regional-connectors.md). Implemented adapters are not proof of configured credentials or successful retrieval. The advertised 14 connected research sources remain unchanged; Singapore websites are not counted as connected simply because their URLs appear here.

- Use SSO, SG Courts Judgments and the responsible regulator through tools actually available in the host, following [authoritative sources](authoritative-sources.md). Disclose blocks, coverage and unavailable text.
- For ACRA/Bizfile, land/title, IP, licence or court records, check whether authorised access, login, payment or a user-supplied extract is needed. Do not infer an official Singapore entity record from GLEIF or a similarly named overseas company. Match the UEN and document date; search absence is not clearance.
- Public judgments are distinct from private court files and electronic filing. Never claim eLitigation filing access from public judgment access.
- Existing local calculators support supplied-rule arithmetic; local law, holidays and cutoffs need verification. Existing document tools support actual installed local engines. Existing sanctions screening covers its stated US/UK/UN lists; it is not a complete Singapore compliance check.
- Preserve query, source, identifiers, version, retrieval time and result status. Do not store credentials, bypass controls, acquire paid records or send confidential documents without authorisation.

If tools are unavailable, work from authorised supplied text within its temporal scope, request missing primary sources and mark checks outstanding. Follow the central [legal-research protocol](../../integrations/legal-research.md) and [matter continuity](../../assets/firm/matter-continuity.md).

SSO automated extraction is limited to 03:00–07:00 Singapore time. Public-judgment reuse requires an applicable permitted purpose or permission. Richer ACRA operations need subscribed API contracts; IRAS needs approved sandbox/production onboarding. Private eLitigation files and filing remain outside these adapters.
