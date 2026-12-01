package com.example.orders.ui.orders

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.filled.FavoriteBorder
import androidx.compose.material3.Icon
import androidx.compose.material3.IconToggleButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import com.example.orders.model.Order
import com.example.orders.model.sampleOrders
import com.example.orders.ui.theme.AppTheme

/**
 * Session 11, "Rows in practice": fixed ends, a weighted middle.
 * - Takes a modifier, applies it once, to the root (API conventions slide).
 * - Doesn't add its own outer padding: the parent decides spacing.
 */
@Composable
fun OrderRow(
    order: Order,
    modifier: Modifier = Modifier,
    isFavourite: Boolean = false,
    onToggleFavourite: (() -> Unit)? = null,
) {
    Row(
        modifier = modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 12.dp),
        horizontalArrangement = Arrangement.spacedBy(12.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        StatusBadge(order)
        Column(Modifier.weight(1f)) {
            Text(order.title, maxLines = 1, overflow = TextOverflow.Ellipsis)
            Text(
                "${order.number} · ${order.placedLabel}",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
        }
        Text(order.total.format(), fontWeight = FontWeight.Bold)
        if (onToggleFavourite != null) {
            // State in, events out: the row doesn't own whether it's a favourite.
            IconToggleButton(checked = isFavourite, onCheckedChange = { onToggleFavourite() }) {
                Icon(
                    if (isFavourite) Icons.Filled.Favorite else Icons.Filled.FavoriteBorder,
                    contentDescription = if (isFavourite) "Remove from favourites" else "Add to favourites",
                )
            }
        }
    }
}

/** A coloured initial. Order matters: clip, then background (session 11, "Order matters"). */
@Composable
private fun StatusBadge(order: Order) {
    Box(
        modifier = Modifier
            .size(40.dp)
            .clip(RoundedCornerShape(12.dp))
            .background(MaterialTheme.colorScheme.secondaryContainer),
        contentAlignment = Alignment.Center,
    ) {
        Text(order.status.name.first().toString(), style = MaterialTheme.typography.titleMedium)
    }
}

@Preview(name = "Light", showBackground = true)
@Preview(name = "Large font", showBackground = true, fontScale = 1.8f)
@Composable
private fun OrderRowPreview() {
    AppTheme { OrderRow(sampleOrders[3]) }
}
