package uk.gov.hmcts.cp.infrastructure;

import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.w3c.dom.Document;
import org.w3c.dom.Element;
import org.w3c.dom.Node;
import org.w3c.dom.NodeList;

import javax.xml.parsers.DocumentBuilderFactory;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

class ApiPolicyTest {

    private static final Path POLICY = Path.of("amp/infrastructure/policies/api-policy.xml");
    private static final String CORRELATION_ID = "X-Correlation-Id";
    private static final String CORRELATION_ID_VALUE =
            "@(context.Request.Headers.GetValueOrDefault(\"X-Correlation-Id\", context.RequestId.ToString()))";

    private static Document policy;

    @BeforeAll
    static void parsePolicy() throws Exception {
        policy = parse(POLICY);
    }

    @Test
    void every_section_should_declare_base_exactly_once() {
        assertThat(childrenOf("inbound", "base")).hasSize(1);
        assertThat(childrenOf("outbound", "base")).hasSize(1);
        assertThat(childrenOf("on-error", "base")).hasSize(1);
    }

    @Test
    void inbound_should_run_base_first_so_an_early_return_cannot_skip_global_policy() {
        assertThat(childrenOf("inbound").getFirst().getTagName()).isEqualTo("base");
    }

    @Test
    void rate_limiting_should_run_before_authentication_so_rejected_calls_are_counted() {
        assertThat(positionOf("rate-limit-by-key")).isLessThan(positionOf("choose"));
    }

    @Test
    void daily_quota_should_run_after_authentication_so_only_real_usage_is_metered() {
        assertThat(positionOf("quota-by-key")).isGreaterThan(positionOf("choose"));
    }

    @ParameterizedTest
    @ValueSource(strings = {
        "amp/infrastructure/policies/api-policy.xml",
        "amp/infrastructure/policies/entra-token-policy.xml"
    })
    void every_early_return_should_set_the_correlation_id(final String policyPath) throws Exception {
        final NodeList earlyReturns = parse(Path.of(policyPath)).getElementsByTagName("return-response");

        assertThat(earlyReturns.getLength()).isPositive();
        for (int i = 0; i < earlyReturns.getLength(); i++) {
            final List<Element> correlationHeaders = elementChildren(earlyReturns.item(i)).stream()
                    .filter(e -> e.getTagName().equals("set-header"))
                    .filter(e -> e.getAttribute("name").equals(CORRELATION_ID))
                    .toList();
            assertThat(correlationHeaders).hasSize(1);
            assertThat(correlationHeaders.getFirst().getAttribute("exists-action")).isEqualTo("override");
            assertThat(correlationHeaders.getFirst().getTextContent().trim()).isEqualTo(CORRELATION_ID_VALUE);
        }
    }

    private static Document parse(final Path path) throws Exception {
        final DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();
        factory.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
        factory.setXIncludeAware(false);
        return factory.newDocumentBuilder().parse(path.toFile());
    }

    private int positionOf(final String tagName) {
        final List<Element> inbound = childrenOf("inbound");
        for (int i = 0; i < inbound.size(); i++) {
            if (inbound.get(i).getTagName().equals(tagName)) {
                return i;
            }
        }
        throw new AssertionError("inbound has no <" + tagName + ">");
    }

    private Element sectionNamed(final String name) {
        return (Element) policy.getElementsByTagName(name).item(0);
    }

    private List<Element> childrenOf(final String section) {
        return elementChildren(sectionNamed(section));
    }

    private static List<Element> elementChildren(final Node parent) {
        final List<Element> children = new ArrayList<>();
        final NodeList nodes = parent.getChildNodes();
        for (int i = 0; i < nodes.getLength(); i++) {
            if (nodes.item(i).getNodeType() == Node.ELEMENT_NODE) {
                children.add((Element) nodes.item(i));
            }
        }
        return children;
    }

    private List<Element> childrenOf(final String section, final String tagName) {
        return childrenOf(section).stream().filter(e -> e.getTagName().equals(tagName)).toList();
    }
}
