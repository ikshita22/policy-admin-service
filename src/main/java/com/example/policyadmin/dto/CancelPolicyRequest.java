package com.example.policyadmin.dto; import jakarta.validation.constraints.NotBlank; public record CancelPolicyRequest(@NotBlank String reason) {}
