# Roadmap

The integrated synthetic development preview is on main. Code, object metadata and parser checks are available; actual SAP activation and runtime remain unverified.

| Delivery track | State | Gate |
| --- | --- | --- |
| Synthetic inventory and modular read services | Implemented | #7 activation/unit |
| Native explorer, context, open roles, differences, history/favorites | Implemented as optional GUI prototype | #7 GUI |
| Migration, transport evidence, batch, basket, drag/drop, simulated review | Implemented on synthetic data | #7 unit/GUI |
| Native transaction and first demo release | Not delivered | #7 approved installation |
| Local read adapters | Draft candidates #31/#33/#35 | Local SAP/security/data protection acceptance |
| RFC read provider | Pure routing boundary implemented; real transport not implemented | #8 approved destination and target-side checks |
| Persistent audit, real approvals and controlled writes/CTS | Unconnected decision policy, atomic gateway contract and structural execution cursor; native persistence/execution not implemented | Separate approved requirements and operational review |

Prioritize defects revealed by [SAP acceptance](acceptance.md) before further feature expansion. No production readiness claim until all relevant integration, authorization and operational tests pass.
