# Regras de Locais

- **MOC obrigatório:** toda localidade geopolítica criada entra em `locais/moc-geopolitica.md`, na hierarquia Continente > País > Cidade > Bairro. Leia o MOC e insira na posição da hierarquia, sem duplicar entrada.
- **Tags de nível:** `local/continente`, `/pais`, `/condado`, `/cidade`, `/bairro`; acidentes geográficos: `/mar`, `/rio`, `/montanha`, `/ilha`, `/arquipelago`, `/regiao`. Consulte `.agents/scripts/tags.sh local`.
- **Cidade como índice:** `## Locais e Pontos de Interesse` lista os POIs só como links. A descrição do estabelecimento fica na nota do POI.
- **POI:** descrição no parágrafo de abertura, mais `Estrutura e Funcionamento` (opcional), `Eventos no Local` e `Proprietários e Frequentadores`.
- **Ruas:** nunca recebem nota. São endereço, ficam em texto simples, e `[[Cidade|Rua ...]]` é proibido.
- **Bairros:** nota curta de índice só quando concentra 2 ou mais POIs ou um arco relevante; ela lista os POIs e cita as ruas como rótulo. Caso contrário, documente na cidade-mãe.
- **Topônimo ambíguo:** se o mesmo nome existe em duas cidades, documente em texto na cidade; uma nota única tornaria o link ambíguo.
- **Cidade ≠ POI ≠ entidade-pai:** nome composto com localidade (`Universidade de Lyon`) exige a nota da localidade (`Lyon`).
