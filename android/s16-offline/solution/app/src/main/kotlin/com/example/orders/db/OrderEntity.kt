package com.example.orders.db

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

/** A table. Indexed on what we sort by (session 16, "Indexes"). */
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
    /** True while a local change hasn't reached the server yet (outbox, session 18). */
    val pending: Boolean = false,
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

@Database(entities = [OrderEntity::class], version = 1, exportSchema = true)
abstract class AppDatabase : RoomDatabase() {
    abstract fun orders(): OrderDao
}
