# Data schema: party

Written by `tools/data/write_schema_docs.gd` from `party_schema.gd`. Do not edit by hand.

## party_knobs

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| party_knobs | knobs | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| attr_baseline | whole | 8 to 12 | The value of an ordinary person; edge 0 starts here (formula 2). | heroes-and-party |  | default for the kind |
| attr_step | whole | 2 to 6 | Points of attribute per point of edge (formula 2); below 1 would divide by zero. | heroes-and-party |  | default for the kind |
| attr_natural_max | whole | 30 to 70 | Highest natural attribute (rule 4); not above attr_final_max. | heroes-and-party |  | default for the kind |
| attr_final_max | whole | 60 to 99 | Highest final attribute (rule 4). | heroes-and-party |  | default for the kind |
| attr_min | whole | 1 to 1 | Lowest attribute (rule 4). Not a knob: fixed at 1, kept as data. | heroes-and-party |  | default for the kind |
| start_attr_total | whole | 70 to 98 | What every calling's starting spread adds up to (rule 3). | heroes-and-party |  | default for the kind |
| pool_limit_cap | whole | 500 to 999 | Highest health or mana limit (formulas 3 and 4). | heroes-and-party |  | default for the kind |
| hurt_pct | whole | 40 to 75 | At or below this share of the limit a hero is Hurt (formula 5); above grave_pct. | heroes-and-party |  | default for the kind |
| grave_pct | whole | 10 to 40 | At or below this share of the limit a hero is Grave (formula 5). | heroes-and-party |  | default for the kind |
| flat_limit_low | whole | -999 to -1 | Lowest flat modifier (rule 13); wide by design, catches faulty data. | heroes-and-party |  | default for the kind |
| flat_limit_high | whole | 1 to 999 | Highest flat modifier (rule 13); wide by design, catches faulty data. | heroes-and-party |  | default for the kind |
| pct_limit_low | whole | -100 to -100 | Lowest percent modifier (rule 13); fixed at -100. | heroes-and-party |  | default for the kind |
| pct_limit_high | whole | 200 to 500 | Highest percent modifier (rule 13). | heroes-and-party |  | default for the kind |
| max_modifiers_per_bearer | whole | 64 to 256 | Most modifiers one bearer holds (rule 13). | heroes-and-party |  | default for the kind |
| hero_name_max | whole | 8 to 16 | Most characters in a hero's name (rule 2). | heroes-and-party |  | default for the kind |

## party_callings

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| party_callings | table | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| id | ident |  | The calling's id; its name is the text key party.calling.<id>.name (rule 3). | heroes-and-party |  | default for the kind |
| base_health | whole | 10 to 80 | Base health (formula 3). | heroes-and-party |  | default for the kind |
| health_per_grit | whole | 1 to 6 | Health per point of final Grit (formula 3). | heroes-and-party |  | default for the kind |
| casting | word | one of , wits, spirit | The casting attribute: empty for none, wits or spirit (rule 3). | heroes-and-party |  | default for the kind |
| base_mana | whole | 0 to 40 | Base mana (formula 4); 0 when the calling casts nothing. | heroes-and-party |  | default for the kind |
| mana_per_point | whole | 0 to 5 | Mana per point of the casting attribute (formula 4); 0 when it casts nothing. | heroes-and-party |  | default for the kind |
| spread | object |  | The starting spread; adds up to start_attr_total (rule 3). | heroes-and-party |  | default for the kind |
| default_hero_name | text | 1 to 16 characters | The name a hero loaded with an empty name takes, cut to hero_name_max when used (Edge Cases; story 020). | heroes-and-party |  | default for the kind |

Rows of `spread`:

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| spread.brawn | whole | from party_knobs.attr_min to from party_knobs.attr_natural_max | Starting natural brawn, attr_min to attr_natural_max (rules 3 and 4). | heroes-and-party |  | default for the kind |
| spread.aim | whole | from party_knobs.attr_min to from party_knobs.attr_natural_max | Starting natural aim, attr_min to attr_natural_max (rules 3 and 4). | heroes-and-party |  | default for the kind |
| spread.quickness | whole | from party_knobs.attr_min to from party_knobs.attr_natural_max | Starting natural quickness, attr_min to attr_natural_max (rules 3 and 4). | heroes-and-party |  | default for the kind |
| spread.grit | whole | from party_knobs.attr_min to from party_knobs.attr_natural_max | Starting natural grit, attr_min to attr_natural_max (rules 3 and 4). | heroes-and-party |  | default for the kind |
| spread.wits | whole | from party_knobs.attr_min to from party_knobs.attr_natural_max | Starting natural wits, attr_min to attr_natural_max (rules 3 and 4). | heroes-and-party |  | default for the kind |
| spread.spirit | whole | from party_knobs.attr_min to from party_knobs.attr_natural_max | Starting natural spirit, attr_min to attr_natural_max (rules 3 and 4). | heroes-and-party |  | default for the kind |
| spread.fortune | whole | from party_knobs.attr_min to from party_knobs.attr_natural_max | Starting natural fortune, attr_min to attr_natural_max (rules 3 and 4). | heroes-and-party |  | default for the kind |

## party_first_party

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| party_first_party | table | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| slot | whole | 1 to 4 | The hero's slot, 1 to 4 (rule 1). | heroes-and-party |  | default for the kind |
| name_text | text | 1 to from party_knobs.hero_name_max characters | The hero's name, the player's words, 1 to hero_name_max characters (rules 2 and 22). | heroes-and-party |  | default for the kind |
| calling | ref | key of table party_callings | The hero's calling (rule 22). | heroes-and-party |  | default for the kind |
| portrait_set | ident |  | The hero's portrait set (rule 2). | heroes-and-party |  | default for the kind |
| voice_set | ident |  | The hero's voice set (rule 2). | heroes-and-party |  | default for the kind |

## party_stats

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| party_stats | table | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| name | ident |  | The stat's name (H&P rule 12). | heroes-and-party |  | default for the kind |
| bearer | word | one of hero, party, creature | The kind of bearer (H&P rule 12). | heroes-and-party |  | default for the kind |
| base | word | one of natural, constant, per_edge, calling, creature | How the base is found (ADR-0018 Decision 3). | heroes-and-party |  | default for the kind |
| base_value | number | 0 to 1000 | The base when base is constant, in lowest to highest. | heroes-and-party |  | default for the kind |
| per_edge | number, optional (default 0.0) | -1000 to 1000 | The amount per point of edge when base is per_edge (ADR-0018 Decision 3); absent, 0. | heroes-and-party |  | default for the kind |
| attribute | ident, optional (default &"") |  | The attribute whose edge a per_edge base reads; absent, none. | heroes-and-party |  | default for the kind |
| lowest | number | 0 to 1000 | The lowest final value. | heroes-and-party |  | default for the kind |
| highest | number | 0 to 1000 | The highest final value. | heroes-and-party |  | default for the kind |
| step | word | one of whole, hundredths | Whole numbers or hundredths (H&P rule 12, formula 1). | heroes-and-party |  | default for the kind |
| tier | whole | 0 to 3 | The stat's tier (H&P rule 12). | heroes-and-party |  | default for the kind |
| owner | ident |  | The owning module. | heroes-and-party |  | default for the kind |

