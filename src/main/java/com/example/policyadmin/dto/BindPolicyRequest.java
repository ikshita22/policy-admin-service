package com.example.policyadmin.dto; import jakarta.validation.constraints.NotNull; import java.util.UUID; public record BindPolicyRequest(@NotNull UUID quoteId) {}
