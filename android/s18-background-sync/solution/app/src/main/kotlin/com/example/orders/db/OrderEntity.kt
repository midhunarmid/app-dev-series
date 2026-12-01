package com.example.orders.db

import androidx.room.AutoMigration
import androidx.room.Database
import androidx.room.Entity
import androidx.room.Index
import androidx.room.PrimaryKey
import androidx.room.RoomDatabase
import com.example.orders.model.Money
import com.example.orders.model.Order
import com.example.orders.model.OrderStatus
import java.time.LocalDate
import java.util.Currency
import java.util.UUID

@Entity(tableName = "orders", indices = [Index("placedOnEpochDay")])
data class OrderEntity(
    @PrimaryKey val id: String,
    val number: String,
    val title: String,
    val status: String,
    val totalMinor: Long,
    val currency: String,
    val placedOnEpochDay: Long,
    val isFavourite: Boolean = false,
    val pending: Boolean = false,
)

/**
 * A change waiting to be sent to the server (session 16, "The outbox pattern").
 * The id doubles as the Idempotency-Key, so a retried request is never applied twice.
 */
@Entity(tableName = "outbox")
data class OutboxEntity(
    @PrimaryKey val id: String = UUID.randomUUID().toString(),
    val type: String,
    val orderId: String,
    val favourite: Boolean,
    val createdAt: Long,
    val attempts: Int = 0,
)

fun OrderEntity.toDomain() = Order(
    id = id,
    number = number,
    title = title,
    status = runCatching { OrderStatus.valueOf(status) }.getOrDefault(OrderStatus.Processing),
    total = Money(totalMinor, Currency.getInstance(currency)),
    placedOn = LocalDate.ofEpochDay(placedOnEpochDay),
)

fun Order.toEntity(isFavourite: Boolean) = OrderEntity(
    id = id,
    number = number,
    title = title,
    status = status.name,
    totalMinor = total.minor,
    currency = total.currency.currencyCode,
    placedOnEpochDay = placedOn.toEpochDay(),
    isFavourite = isFavourite,
)

/**
 * Version 2 adds the outbox table. Room writes this simple migration itself from the
 * exported schemas in app/schemas (session 16, "Migrations"). Never destructive.
 */
@Database(
    entities = [OrderEntity::class, OutboxEntity::class],
    version = 2,
    autoMigrations = [AutoMigration(from = 1, to = 2)],
    exportSchema = true,
)
abstract class AppDatabase : RoomDatabase() {
    abstract fun orders(): OrderDao
}
