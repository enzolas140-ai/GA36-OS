# GA36-OS — projeto de firmware

## Objetivo
Criar uma distribuição personalizada para aparelhos com placa GA36-MB, baseada no código aberto do goodluckOS. O alvo é a família GA36, não os R36S genuínos com Rockchip RK3326.

## Base técnica
- Upstream: https://github.com/CodeZombie/goodluckOS
- Licença da base: GPL-2.0; manter avisos e licenças dos componentes.
- SoCs visados: Allwinner A23 e Allwinner A33.
- Device trees disponíveis: A23/panel 1, A23/panel 2, A33/panel 1 e A33/panel 2.
- Kernel e drivers GA36-MB de display/gamepad.
- GPU Mali com Lima/Mesa conforme a configuração upstream.
- Root filesystem baseado em Buildroot.
- Interface principal escolhida: Kennel v1.2.0; Puppy permanece como fallback.

## Estado do desenvolvimento
- [x] Clonar a base goodluckOS em Documentos/GA36-OS.
- [x] Criar branch de trabalho ga36-custom-dev.
- [x] Confirmar a matriz de device trees A23/A33 × painel 1/2.
- [x] Adicionar o Kennel como submódulo fixado na tag v1.2.0.
- [x] Integrar o pacote ARMHF do Kennel ao home/overlay.
- [x] Configurar inicialização Kennel-first com fallback para Puppy.
- [x] Preservar o perfil goodluckos.ini e os atalhos .puppy.
- [x] Verificar hash do pacote e arquitetura ELF32 ARM dos seis executáveis.
- [ ] Confirmar dependências no rootfs final e compatibilidade de versões de glibc.
- [ ] Preparar ambiente Linux/Docker ou Podman.
- [ ] Compilar kernel e rootfs.
- [ ] Gerar imagem-base.
- [ ] Integrar os dados de boot específicos da placa.
- [ ] Testar A23/A33 e cada variante de painel no hardware real.

## Compatibilidade e validação
A árvore goodluckOS oferece variantes A23 e A33. O Kennel upstream tem como alvo principal documentado a GA36-MB A23 com painel 640×480; A33 e painéis alternativos ainda precisam de ensaio físico. A presença dos binários no overlay não significa, por si só, que o sistema completo já foi testado no console.

## Ambiente de build verificado em 27/11/2026
- Windows, Git e Python instalados.
- Sem Docker/Podman detectados.
- WSL sem distribuição Linux utilizável.
- Aproximadamente 4,1 GB livres em C:; insuficiente para planejar um build completo de Buildroot.
- Nenhuma imagem foi compilada ou gravada.

## Segurança
1. Não misturar imagens GA36 com firmware de R36S RK3326.
2. Preservar o bootloader original do fabricante e não redistribuir dumps proprietários.
3. Não incluir ROMs, BIOS proprietárias ou jogos comerciais.
4. Não gravar cartões SD durante o desenvolvimento.
5. Distinguir sempre “compila”, “arranca” e “testado no hardware”.

## GitHub Actions and release
- [x] Configure CI jobs for kernel, Buildroot rootfs, Kennel integration and four base images.
- [x] Add runtime-symbol validation for Kennel against the built rootfs.
- [ ] Run the first complete GitHub Actions build.
- [ ] Publish the base-image prerelease after successful CI.
- [ ] Prepare a bootable image using the matching original vendor boot region.
