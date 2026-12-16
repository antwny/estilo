package com.estilotienda.api.servicio;

import com.estilotienda.api.dto.admin.ProductoStockAdminDto;
import com.estilotienda.api.dto.admin.ResumenAdminDto;
import com.estilotienda.api.dto.admin.VentaDiaAdminDto;
import com.estilotienda.api.dto.pedido.PedidoResumenDto;
import com.estilotienda.api.dominio.EstadoPedido;
import com.estilotienda.api.dominio.Rol;
import com.estilotienda.api.repositorio.PedidoRepository;
import com.estilotienda.api.repositorio.ProductoRepository;
import com.estilotienda.api.repositorio.UsuarioRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class PanelAdminService {

    private final PedidoRepository pedidoRepository;
    private final ProductoRepository productoRepository;
    private final UsuarioRepository usuarioRepository;
    private final PedidoService pedidoService;

    @Transactional(readOnly = true)
    public ResumenAdminDto resumen() {
        LocalDate hoy = LocalDate.now();
        LocalDate inicioSemana = hoy.minusDays(6);
        LocalDate inicioSemanaAnterior = hoy.minusDays(13);
        LocalDateTime desde = inicioSemanaAnterior.atStartOfDay();

        Map<LocalDate, BigDecimal> ventasPorDia = new HashMap<>();
        Map<LocalDate, Long> pedidosPorDia = new HashMap<>();

        for (Object[] fila : pedidoRepository.ventasDesde(desde, EstadoPedido.CANCELADO)) {
            LocalDateTime fecha = (LocalDateTime) fila[0];
            BigDecimal total = (BigDecimal) fila[1];
            LocalDate dia = fecha.toLocalDate();
            ventasPorDia.merge(dia, total, BigDecimal::add);
            pedidosPorDia.merge(dia, 1L, Long::sum);
        }

        List<VentaDiaAdminDto> serie = inicioSemana.datesUntil(hoy.plusDays(1))
                .map(dia -> new VentaDiaAdminDto(
                        dia,
                        etiquetaDia(dia),
                        ventasPorDia.getOrDefault(dia, BigDecimal.ZERO),
                        pedidosPorDia.getOrDefault(dia, 0L)
                ))
                .toList();

        BigDecimal ventasSemana = sumarRango(ventasPorDia, inicioSemana, hoy);
        BigDecimal ventasSemanaAnterior = sumarRango(
                ventasPorDia,
                inicioSemanaAnterior,
                inicioSemana.minusDays(1)
        );

        List<ProductoStockAdminDto> stockBajo = productoRepository
                .findTop6ByActivoTrueAndStockLessThanEqualOrderByStockAsc(ProductoService.UMBRAL_STOCK_BAJO)
                .stream()
                .map(ProductoStockAdminDto::desde)
                .toList();

        List<PedidoResumenDto> pedidosRecientes = pedidoService.recientes(5);

        return new ResumenAdminDto(
                valorSeguro(pedidoRepository.sumarVentas(EstadoPedido.CANCELADO)),
                ventasSemana,
                ventasSemanaAnterior,
                pedidoRepository.count(),
                pedidoRepository.countByEstadoIn(List.of(EstadoPedido.PENDIENTE, EstadoPedido.CONFIRMADO)),
                pedidoRepository.countByFechaCreacionGreaterThanEqual(hoy.atStartOfDay()),
                usuarioRepository.countByRol(Rol.USUARIO),
                productoRepository.countByActivoTrue(),
                productoRepository.countByActivoTrueAndStockLessThanEqual(ProductoService.UMBRAL_STOCK_BAJO),
                serie,
                pedidosRecientes,
                stockBajo
        );
    }

    private BigDecimal sumarRango(Map<LocalDate, BigDecimal> ventas, LocalDate desde, LocalDate hasta) {
        BigDecimal total = BigDecimal.ZERO;
        for (LocalDate dia = desde; !dia.isAfter(hasta); dia = dia.plusDays(1)) {
            total = total.add(ventas.getOrDefault(dia, BigDecimal.ZERO));
        }
        return total;
    }

    private BigDecimal valorSeguro(BigDecimal valor) {
        return valor == null ? BigDecimal.ZERO : valor;
    }

    private String etiquetaDia(LocalDate fecha) {
        return switch (fecha.getDayOfWeek()) {
            case MONDAY -> "lun";
            case TUESDAY -> "mar";
            case WEDNESDAY -> "mié";
            case THURSDAY -> "jue";
            case FRIDAY -> "vie";
            case SATURDAY -> "sáb";
            case SUNDAY -> "dom";
        };
    }
}
