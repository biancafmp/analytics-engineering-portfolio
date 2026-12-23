# Reconciliação financeira | Olist

## Objetivo e escopo

Análise exploratória da consistência entre **pagamentos registrados por pedido** (`analytics.fct_orders.total_payment_value`) e **preço dos itens mais frete** (`analytics.fct_order_items.item_total_value`). A unidade de comparação é `order_id`, com itens agregados antes da junção, evitando multiplicar valores.

**Fonte:** Brazilian E-Commerce Public Dataset by Olist (base histórica de 2016 a 2018). **Evidência:** consultas executadas localmente no DuckDB e resultados reportados durante a investigação. Não se trata de validação de receita contábil, liquidação financeira efetiva ou reembolso.

## Totais observados

| Métrica | Valor (R$) |
| --- | ---: |
| Preços dos itens | 13.591.643,70 |
| Frete | 2.251.909,54 |
| Itens + frete | 15.843.553,24 |
| Pagamentos registrados | 16.008.872,12 |
| **Diferença líquida (pagamentos menos itens + frete)** | **165.318,88** |

## Segmentação por pedido

| Situação | Pedidos | Pagamentos (R$) | Itens + frete (R$) | Diferença (R$) |
| --- | ---: | ---: | ---: | ---: |
| Sem itens correspondentes | 775 | 162.591,95 | 0,00 | +162.591,95 |
| Sem valor de pagamento | 1 | 0,00 | 143,46 | -143,46 |
| Divergentes (diferença absoluta > R$ 0,01) | 303 | 53.192,06 | 50.321,00 | +2.871,06 |
| Conciliados pela tolerância | 98.362 | 15.793.088,11 | 15.793.088,78 | -0,67 |
| **Total** | **99.441** | **16.008.872,12** | **15.843.553,24** | **+165.318,88** |

> A rubrica “sem valor de pagamento” descreve *NULL ou ausência de correspondência* na comparação, não prova ausência econômica de pagamento. Os totais de grupos usam `COALESCE(..., 0)` apenas para reconciliar numericamente; isso não converte NULL em pagamento zero na fonte.

### Pedidos sem itens por status

| Status | Pedidos | Pagamentos (R$) |
| --- | ---: | ---: |
| unavailable | 603 | 124.339,02 |
| canceled | 164 | 37.337,87 |
| created | 5 | 688,10 |
| invoiced | 2 | 149,23 |
| shipped | 1 | 77,73 |
| **Total** | **775** | **162.591,95** |

Os status `unavailable` e `canceled` somam 767 dos 775 pedidos sem itens. Não inferir recebimento definitivo nem reembolso somente a partir de registros de pagamento.

### Pedidos com diferença superior a R$ 0,01

- 299 `delivered`: diferença líquida **+R$ 2.832,14**.
- 2 `shipped`: **+R$ 6,91**.
- 2 `canceled`: **+R$ 32,01**.
- Nesse grupo: 264 pagamentos maiores e 39 menores que itens + frete; maior diferença individual absoluta: **R$ 182,81**.

## Rastreabilidade e investigação da possível causa

1. **Verificação da origem:** no pedido `ce6d150fb29ada17d2082f4847107665`, a origem e o staging apresentam produto R$ 1.299,00 e frete R$ 104,66; a origem e a camada analítica apresentam pagamento R$ 1.586,47, `credit_card`, 10 parcelas, um registro de pagamento. Portanto a diferença de **+R$ 182,81 já está na origem** para esse pedido.
2. **Outros seis pedidos selecionados:** os totais da camada `raw` coincidiram com os de `marts` para itens e pagamentos. Cinco exibiram diferenças positivas e um negativa; todos tinham um pagamento de cartão de crédito. Essas verificações são **amostrais**, não uma prova para toda a base.
3. **Meio de pagamento, apenas pedidos entregues com itens e pagamento único:** cartão de crédito 71.843 pedidos, 261 divergentes (0,36%); boleto 19.191, 14 (0,07%); débito 1.483, 7 (0,47%); voucher 1.085, nenhum. São populações restritas, não o universo integral de 99.441 pedidos.
4. **Padrões percentuais:** em pedidos divergentes, repetem-se acréscimos próximos de 13,02% e 15,50%. Exemplos com 10 parcelas apresentam 13,02% e 13,03%; mas os mesmos percentuais aparecem com outras quantidades de parcelas.
5. **Tempo e vendedores:** padrões semelhantes ocorreram em diferentes datas. Ao restringir a pedidos com um único vendedor, o grupo de cerca de 13% incluiu 55 pedidos e 47 vendedores distintos; o de cerca de 15,5%, 36 pedidos e 33 vendedores. Isso enfraquece a hipótese de concentração exclusiva em poucos vendedores, mas não descarta regras específicas.
6. **Exceções:** há pagamentos menores que itens + frete e diferentes percentuais para a mesma quantidade de parcelas.

## Conclusão e limites de evidência

**Conclusão validada:** a reconciliação global fecha em **R$ 165.318,88**; a maior contribuição líquida é dos pedidos sem itens, sobretudo com status `unavailable` e `canceled`. Nos exemplos conferidos, as diferenças já constam nos registros brutos. Detectamos acréscimos percentuais recorrentes entre parcelas, datas e vendedores.

**Hipótese, não fato:** juros de parcelamento, taxas ou ajustes comerciais podem produzir padrões semelhantes, mas os campos avaliados **não identificam explicitamente** a natureza dos acréscimos. Não afirmar que sejam juros, descontos, comissões ou erros de ETL sem novas evidências.

**Política para indicadores e Power BI:**
- Publicar **valor de itens com frete** e **pagamentos registrados** como métricas **distintas**, com essas denominações.
- Não chamar qualquer dessas duas medidas de *receita reconhecida* sem definição contábil e regra de negócio apropriada.
- Não alocar a diferença global arbitrariamente entre itens/produtos; respeitar a granularidade de cada fato.
- Apresentar as exceções por status e uma nota de limitação da origem.

## Reprodutibilidade e qualidade

Modelos relevantes: `stg_order_items`, `stg_payments`, `int_payments_by_order`, `fct_order_items`, `fct_orders`. O projeto teve 53 testes dbt aprovados na execução reportada antes desta investigação. Esse resultado **não substitui** testes específicos de reconciliação das duas medidas.

Consultas de reconciliação realizadas em modo de leitura no arquivo local `data/olist.duckdb`. Critério de divergência aplicado às duas medidas disponíveis: `ABS(payment_total - items_total) > 0.01`. Tolerância monetária de R$ 0,01 por pedido. Linhas sem correspondência foram identificadas em categoria separada.

**Próximas melhorias opcionais:** criar uma consulta dbt de auditoria que reproduza a segmentação; registrar data/versão do dataset e hash dos CSVs; investigar documentação transacional adicional ou regras de parcelamento caso se tornem disponíveis.

## Referências

- Dataset oficial Olist: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
- Documentação dbt (data tests): https://docs.getdbt.com/docs/build/data-tests
- Evidências numéricas: saídas de consultas locais durante a sessão de investigação.
