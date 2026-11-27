const _moneyFields = 'amount currencyCode';

const _productCardFields = '''
  id
  handle
  title
  featuredImage { url altText }
  priceRange { minVariantPrice { $_moneyFields } }
''';

const productsQuery = '''
query Products(\$first: Int!, \$after: String, \$query: String) {
  products(first: \$first, after: \$after, query: \$query) {
    pageInfo { hasNextPage endCursor }
    edges { node { $_productCardFields } }
  }
}
''';

const productQuery = '''
query Product(\$handle: String!) {
  product(handle: \$handle) {
    $_productCardFields
    description
    images(first: 10) { edges { node { url altText } } }
    options { name values }
    variants(first: 100) {
      edges {
        node {
          id
          title
          availableForSale
          price { $_moneyFields }
          compareAtPrice { $_moneyFields }
          selectedOptions { name value }
          image { url altText }
        }
      }
    }
  }
}
''';

const _cartFields = '''
  id
  checkoutUrl
  totalQuantity
  cost {
    subtotalAmount { $_moneyFields }
    totalAmount { $_moneyFields }
  }
  lines(first: 100) {
    edges {
      node {
        id
        quantity
        cost { totalAmount { $_moneyFields } }
        merchandise {
          ... on ProductVariant {
            id
            title
            image { url altText }
            price { $_moneyFields }
            product { title handle }
          }
        }
      }
    }
  }
''';

const cartQuery = '''
query Cart(\$id: ID!) { cart(id: \$id) { $_cartFields } }
''';

const cartCreateMutation = '''
mutation CartCreate(\$input: CartInput!) {
  cartCreate(input: \$input) {
    cart { $_cartFields }
    userErrors { field message }
  }
}
''';

const cartLinesAddMutation = '''
mutation CartLinesAdd(\$cartId: ID!, \$lines: [CartLineInput!]!) {
  cartLinesAdd(cartId: \$cartId, lines: \$lines) {
    cart { $_cartFields }
    userErrors { field message }
  }
}
''';

const cartLinesUpdateMutation = '''
mutation CartLinesUpdate(\$cartId: ID!, \$lines: [CartLineUpdateInput!]!) {
  cartLinesUpdate(cartId: \$cartId, lines: \$lines) {
    cart { $_cartFields }
    userErrors { field message }
  }
}
''';

const cartLinesRemoveMutation = '''
mutation CartLinesRemove(\$cartId: ID!, \$lineIds: [ID!]!) {
  cartLinesRemove(cartId: \$cartId, lineIds: \$lineIds) {
    cart { $_cartFields }
    userErrors { field message }
  }
}
''';
