package com.estilotienda.api.dto.admin;

import com.estilotienda.api.dto.pedido.PedidoResumenDto;

import java.math.BigDecimal;
import java.util.List;

public record ResumenAdminDto(
        BigDecimal ventasTotales,
        BigDecimal ventasSemana,
        BigDecimal ventasSemanaAnterior,
        long pedidosTotales,
        long pedidosPorAtender,
        long pedidosHoy,
        long clientes,
        long productosActivos,
        long productosStockBajo,
        List<VentaDiaAdminDto> ventasUltimos7Dias,
        List<PedidoResumenDto> pedidosRecientes,
        List<ProductoStockAdminDto> stockBajo
) {
}
