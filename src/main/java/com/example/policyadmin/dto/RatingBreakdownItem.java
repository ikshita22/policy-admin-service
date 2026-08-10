package com.example.policyadmin.dto; import java.math.BigDecimal; public record RatingBreakdownItem(String ruleKey,String description,BigDecimal appliedValue,BigDecimal resultingAmount) {}
