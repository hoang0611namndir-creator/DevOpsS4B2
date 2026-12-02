package com.storex.backend;

import java.util.ArrayList;
import java.util.List;

import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/products")
public class ProductController {

    private final ProductRepository repository;

    public ProductController(ProductRepository repository) {
        this.repository = repository;
    }

    // Result is cached in Redis (key "products::SimpleKey []")
    @GetMapping
    @Cacheable("products")
    public List<Product> findAll() {
        return new ArrayList<>(repository.findAll());
    }

    // Adding a product clears the cached list
    @PostMapping
    @CacheEvict(value = "products", allEntries = true)
    public Product create(@RequestBody Product product) {
        return repository.save(product);
    }
}
