package com.example.policyadmin.dto; import java.math.BigDecimal; import java.util.List; public record RatingResult(BigDecimal premium,List<RatingBreakdownItem> breakdown) {}
