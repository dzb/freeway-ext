package com.jujin.freeway.fleet.server;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import com.jujin.freeway.cloud.discovery.ServiceEndpoint;
import com.jujin.freeway.cloud.discovery.ServiceHealth;
import com.jujin.freeway.cloud.discovery.ServiceInstance;
import com.jujin.freeway.cloud.observe.MetricsDefault;
import java.time.Duration;
import java.time.Instant;
import org.junit.jupiter.api.Test;

class FleetMaintenanceHookTest {

  @Test
  void aPositiveSubmillisecondIntervalActuallyRunsCleanup() throws InterruptedException {
    MemLeaseStore store = new MemLeaseStore();
    store.register(
        ServiceInstance.of("svc", "i1", ServiceEndpoint.of("http", "127.0.0.1", 8080)),
        new ServiceHealth(true, true, Instant.EPOCH));
    FleetMaintenanceHook hook =
        new FleetMaintenanceHook(
            store, new FleetServerOptions(Duration.ofSeconds(30), Duration.ofNanos(500_000)), null);
    try {
      hook.start(null);
      long deadline = System.nanoTime() + Duration.ofSeconds(5).toNanos();
      while (store.instanceCount() != 0 && System.nanoTime() < deadline) {
        Thread.sleep(5);
      }
      assertEquals(0, store.instanceCount());
    } finally {
      hook.stop(null);
    }
  }

  @Test
  void evictionRemovesStaleLeasesAndCountsTheWork() throws InterruptedException {
    MemLeaseStore store = new MemLeaseStore();
    store.register(ServiceInstance.of("svc", "i1", ServiceEndpoint.of("http", "127.0.0.1", 8080)));
    MetricsDefault metrics = new MetricsDefault();
    FleetMaintenanceHook hook =
        new FleetMaintenanceHook(
            store, new FleetServerOptions(Duration.ofMillis(1), Duration.ofSeconds(1)), metrics);

    Thread.sleep(5);
    hook.evict();

    assertEquals(0, store.instanceCount());
    assertTrue(metrics.counterValue("fleet.server.eviction") > 0);
  }
}
