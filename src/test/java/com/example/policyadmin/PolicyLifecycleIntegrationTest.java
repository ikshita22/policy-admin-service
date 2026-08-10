package com.example.policyadmin;

import com.example.policyadmin.dto.*;
import com.example.policyadmin.entity.Address;
import com.example.policyadmin.entity.Quote;
import com.example.policyadmin.entity.enums.*;
import com.example.policyadmin.service.*;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import java.math.BigDecimal;
import java.time.LocalDate;
import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@Testcontainers
class PolicyLifecycleIntegrationTest {
    @Container static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:16-alpine");
    @Autowired QuoteService quotes;
    @Autowired PolicyService policies;
    @DynamicPropertySource static void database(DynamicPropertyRegistry r) { r.add("spring.datasource.url", postgres::getJdbcUrl); r.add("spring.datasource.username", postgres::getUsername); r.add("spring.datasource.password", postgres::getPassword); }
    @Test void quoteBindRenewCancel() {
        Address address = new Address("1 Main Street","Pune","MH","411001","India");
        CreateCustomerRequest customer = new CreateCustomerRequest("Asha","Shah","asha.lifecycle@example.com","9999999999", LocalDate.of(1990,1,1),address);
        RiskProfileRequest risk = new RiskProfileRequest(new BigDecimal("5000000"),2015, ConstructionType.CONCRETE,address,0,true,false);
        Quote quote = quotes.create(new CreateQuoteRequest(null,customer,risk,CoverageType.STANDARD,new BigDecimal("3000000")));
        var policy = policies.bind(quote.getId());
        assertEquals(PolicyStatus.ACTIVE, policy.getStatus());
        assertEquals(PolicyStatus.ACTIVE, policies.renew(policy.getId()).getStatus());
        assertEquals(PolicyStatus.CANCELLED, policies.cancel(policy.getId(),"Customer request").getStatus());
    }
}
